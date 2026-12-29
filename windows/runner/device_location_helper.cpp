#include "device_location_helper.h"

#include <roapi.h>
#include <windows.devices.geolocation.h>
#include <windows.foundation.h>
#include <wrl/client.h>
#include <wrl/wrappers/corewrappers.h>

#include <chrono>
#include <cmath>
#include <string>
#include <thread>

namespace {

using ABI::Windows::Devices::Geolocation::BasicGeoposition;
using ABI::Windows::Devices::Geolocation::GeolocationAccessStatus;
using ABI::Windows::Devices::Geolocation::GeolocationAccessStatus_Allowed;
using ABI::Windows::Devices::Geolocation::GeolocationAccessStatus_Denied;
using ABI::Windows::Devices::Geolocation::IGeocoordinate;
using ABI::Windows::Devices::Geolocation::IGeocoordinateWithPoint;
using ABI::Windows::Devices::Geolocation::IGeolocator;
using ABI::Windows::Devices::Geolocation::IGeolocatorStatics;
using ABI::Windows::Devices::Geolocation::IGeopoint;
using ABI::Windows::Devices::Geolocation::IGeoposition;
using ABI::Windows::Devices::Geolocation::PositionAccuracy_Default;
using ABI::Windows::Foundation::AsyncStatus;
using ABI::Windows::Foundation::IAsyncInfo;
using ABI::Windows::Foundation::IAsyncOperation;
using Microsoft::WRL::ComPtr;
using Microsoft::WRL::Wrappers::HStringReference;

flutter::EncodableMap MakeErrorResult(const char* status, const char* reason) {
  flutter::EncodableMap map;
  map[flutter::EncodableValue("status")] = flutter::EncodableValue(status);
  map[flutter::EncodableValue("reason")] = flutter::EncodableValue(reason);
  return map;
}

template <typename T>
bool WaitForAsyncOperation(IAsyncOperation<T>* op,
                           int timeout_ms,
                           const std::shared_ptr<std::atomic<bool>>& alive,
                           AsyncStatus* out_status) {
  if (!op || !out_status) return false;
  ComPtr<IAsyncInfo> info;
  if (FAILED(op->QueryInterface(IID_PPV_ARGS(&info))) || !info) {
    return false;
  }

  const auto deadline = std::chrono::steady_clock::now() +
                        std::chrono::milliseconds(timeout_ms);
  while (alive->load() && std::chrono::steady_clock::now() < deadline) {
    AsyncStatus status = AsyncStatus::Started;
    if (FAILED(info->get_Status(&status))) {
      return false;
    }
    if (status != AsyncStatus::Started) {
      *out_status = status;
      return true;
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
  }

  info->Cancel();
  *out_status = AsyncStatus::Canceled;
  return false;
}

}  // namespace

DeviceLocationHelper::DeviceLocationHelper(HWND owner_hwnd,
                                           flutter::BinaryMessenger* messenger)
    : owner_hwnd_(owner_hwnd) {
  if (messenger) {
    channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
        messenger, "me.huanmeng.lumenflow/device_location",
        &flutter::StandardMethodCodec::GetInstance());
    channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          this->HandleMethodCall(call, std::move(result));
        });
  }
}

DeviceLocationHelper::~DeviceLocationHelper() {
  alive_flag_->store(false);
  if (channel_) {
    channel_->SetMethodCallHandler(nullptr);
    channel_.reset();
  }
}

void DeviceLocationHelper::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() != "getCurrentPosition") {
    result->NotImplemented();
    return;
  }

  int timeout_ms = 10000;
  if (const auto* args =
          std::get_if<flutter::EncodableMap>(call.arguments())) {
    auto it = args->find(flutter::EncodableValue("timeoutMs"));
    if (it != args->end()) {
      if (const auto* iv = std::get_if<int32_t>(&it->second)) {
        timeout_ms = *iv;
      } else if (const auto* lv = std::get_if<int64_t>(&it->second)) {
        timeout_ms = static_cast<int>(*lv);
      }
    }
  }
  if (timeout_ms < 2000) timeout_ms = 2000;
  if (timeout_ms > 20000) timeout_ms = 20000;

  auto shared_result =
      std::shared_ptr<flutter::MethodResult<flutter::EncodableValue>>(
          std::move(result));
  auto alive = alive_flag_;
  HWND hwnd = owner_hwnd_;

  std::thread([hwnd, timeout_ms, alive, shared_result]() {
    flutter::EncodableMap payload =
        QueryLocationBlocking(hwnd, timeout_ms, alive);
    if (alive->load()) {
      shared_result->Success(flutter::EncodableValue(std::move(payload)));
    }
  }).detach();
}

flutter::EncodableMap DeviceLocationHelper::QueryLocationBlocking(
    HWND /*owner_hwnd*/,
    int timeout_ms,
    std::shared_ptr<std::atomic<bool>> alive_flag) {
  const HRESULT ro_hr = ::RoInitialize(RO_INIT_MULTITHREADED);
  const bool should_uninit = SUCCEEDED(ro_hr);
  struct RoScope {
    bool active;
    ~RoScope() {
      if (active) ::RoUninitialize();
    }
  } ro_scope{should_uninit};

  HStringReference class_id(
      RuntimeClass_Windows_Devices_Geolocation_Geolocator);

  // 1. Check / request modern Windows 10/11 system location permission (allow 30s for user prompt).
  ComPtr<IGeolocatorStatics> statics;
  if (SUCCEEDED(::RoGetActivationFactory(class_id.Get(),
                                         IID_PPV_ARGS(&statics))) &&
      statics) {
    ComPtr<IAsyncOperation<GeolocationAccessStatus>> access_op;
    if (SUCCEEDED(statics->RequestAccessAsync(&access_op)) && access_op) {
      AsyncStatus access_async_status = AsyncStatus::Error;
      if (!WaitForAsyncOperation(access_op.Get(), 30000, alive_flag,
                                 &access_async_status)) {
        return MakeErrorResult("timeout",
                               "Timed out waiting for Windows location access");
      }
      if (access_async_status == AsyncStatus::Completed) {
        GeolocationAccessStatus access_status = GeolocationAccessStatus_Denied;
        if (SUCCEEDED(access_op->GetResults(&access_status))) {
          if (access_status == GeolocationAccessStatus_Denied) {
            return MakeErrorResult(
                "denied",
                "Windows location access is denied in privacy settings");
          }
          if (access_status != GeolocationAccessStatus_Allowed) {
            return MakeErrorResult(
                "disabled", "Windows location access is unavailable");
          }
        }
      }
    }
  }

  // 2. Activate Geolocator and request a single position fix.
  ComPtr<IInspectable> inspectable;
  if (FAILED(::RoActivateInstance(class_id.Get(), &inspectable)) ||
      !inspectable) {
    return MakeErrorResult("unavailable",
                           "Failed to activate Windows Geolocator");
  }

  ComPtr<IGeolocator> geolocator;
  if (FAILED(inspectable.As(&geolocator)) || !geolocator) {
    return MakeErrorResult("unavailable",
                           "Windows Geolocator interface unavailable");
  }

  geolocator->put_DesiredAccuracy(PositionAccuracy_Default);

  // Accept up to 15-minute cached Windows location for fast response.
  ABI::Windows::Foundation::TimeSpan max_age{};
  max_age.Duration = 15LL * 60LL * 10000000LL;  // 15 minutes in 100ns ticks
  ABI::Windows::Foundation::TimeSpan win_timeout{};
  win_timeout.Duration = static_cast<INT64>(timeout_ms) * 10000LL;

  ComPtr<IAsyncOperation<ABI::Windows::Devices::Geolocation::Geoposition*>>
      pos_op;
  HRESULT pos_hr = geolocator->GetGeopositionAsyncWithAgeAndTimeout(
      max_age, win_timeout, &pos_op);
  if (FAILED(pos_hr) || !pos_op) {
    pos_hr = geolocator->GetGeopositionAsync(&pos_op);
  }
  if (FAILED(pos_hr) || !pos_op) {
    return MakeErrorResult("unavailable",
                           "Failed to start Windows location query");
  }

  AsyncStatus pos_status = AsyncStatus::Error;
  if (!WaitForAsyncOperation(pos_op.Get(), timeout_ms, alive_flag,
                             &pos_status)) {
    return MakeErrorResult("timeout", "Timed out waiting for Windows location");
  }
  if (pos_status != AsyncStatus::Completed) {
    return MakeErrorResult("unavailable",
                           "Windows location query did not complete");
  }

  ComPtr<IGeoposition> geoposition;
  if (FAILED(pos_op->GetResults(&geoposition)) || !geoposition) {
    return MakeErrorResult("unavailable", "Windows returned empty geoposition");
  }

  ComPtr<IGeocoordinate> coordinate;
  if (FAILED(geoposition->get_Coordinate(&coordinate)) || !coordinate) {
    return MakeErrorResult("unavailable", "Windows returned empty coordinate");
  }

  double lat = 0.0;
  double lon = 0.0;
  bool has_coords = false;

  ComPtr<IGeocoordinateWithPoint> with_point;
  if (SUCCEEDED(coordinate.As(&with_point)) && with_point) {
    ComPtr<IGeopoint> point;
    if (SUCCEEDED(with_point->get_Point(&point)) && point) {
      BasicGeoposition basic{};
      if (SUCCEEDED(point->get_Position(&basic))) {
        lat = basic.Latitude;
        lon = basic.Longitude;
        has_coords = true;
      }
    }
  }

  if (!has_coords || !std::isfinite(lat) || !std::isfinite(lon) ||
      lat < -90.0 || lat > 90.0 || lon < -180.0 || lon > 180.0) {
    return MakeErrorResult("unavailable",
                           "Windows location returned invalid coordinates");
  }

  DOUBLE accuracy = 0.0;
  const bool has_acc = SUCCEEDED(coordinate->get_Accuracy(&accuracy)) &&
                       std::isfinite(accuracy) && accuracy >= 0.0;

  flutter::EncodableMap ok;
  ok[flutter::EncodableValue("status")] = flutter::EncodableValue("ok");
  ok[flutter::EncodableValue("latitude")] = flutter::EncodableValue(lat);
  ok[flutter::EncodableValue("longitude")] = flutter::EncodableValue(lon);
  if (has_acc) {
    ok[flutter::EncodableValue("accuracyMeters")] =
        flutter::EncodableValue(static_cast<double>(accuracy));
  }
  ok[flutter::EncodableValue("provider")] =
      flutter::EncodableValue("windows_geolocator");
  return ok;
}

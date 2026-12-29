#ifndef RUNNER_DEVICE_LOCATION_HELPER_H_
#define RUNNER_DEVICE_LOCATION_HELPER_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <atomic>
#include <memory>

// Native Windows bridge for OS location permission via COM ILocation API.
class DeviceLocationHelper {
 public:
  DeviceLocationHelper(HWND owner_hwnd, flutter::BinaryMessenger* messenger);
  ~DeviceLocationHelper();

  DeviceLocationHelper(const DeviceLocationHelper&) = delete;
  DeviceLocationHelper& operator=(const DeviceLocationHelper&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  static flutter::EncodableMap QueryLocationBlocking(
      HWND owner_hwnd,
      int timeout_ms,
      std::shared_ptr<std::atomic<bool>> alive_flag);

  HWND owner_hwnd_ = nullptr;
  std::shared_ptr<std::atomic<bool>> alive_flag_ =
      std::make_shared<std::atomic<bool>>(true);
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

#endif  // RUNNER_DEVICE_LOCATION_HELPER_H_

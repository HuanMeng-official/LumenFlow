#include "desktop_transfer_helper.h"

#include <ole2.h>
#include <shellapi.h>
#include <wincodec.h>
#include <wrl/client.h>

#include <atomic>
#include <cstdint>
#include <cstring>

namespace {

using Microsoft::WRL::ComPtr;

std::string WideToUtf8(const wchar_t* wide, int wide_len = -1) {
  if (!wide) return {};
  const int required = ::WideCharToMultiByte(
      CP_UTF8, 0, wide, wide_len, nullptr, 0, nullptr, nullptr);
  if (required <= 0) return {};
  std::string out(static_cast<size_t>(required), '\0');
  ::WideCharToMultiByte(CP_UTF8, 0, wide, wide_len, out.data(), required,
                        nullptr, nullptr);
  if (wide_len == -1 && !out.empty() && out.back() == '\0') {
    out.pop_back();
  }
  return out;
}

std::vector<std::string> ExtractDropFilePaths(HDROP hdrop) {
  std::vector<std::string> paths;
  if (!hdrop) return paths;

  const UINT count = ::DragQueryFileW(hdrop, 0xFFFFFFFF, nullptr, 0);
  paths.reserve(count);
  for (UINT i = 0; i < count; ++i) {
    const UINT len = ::DragQueryFileW(hdrop, i, nullptr, 0);
    if (len == 0) continue;
    std::wstring buffer(static_cast<size_t>(len) + 1, L'\0');
    if (::DragQueryFileW(hdrop, i, buffer.data(), len + 1) > 0) {
      std::string utf8 = WideToUtf8(buffer.c_str(), static_cast<int>(len));
      if (!utf8.empty()) {
        paths.push_back(std::move(utf8));
      }
    }
  }
  return paths;
}

bool EncodeWicSourceToPng(IWICImagingFactory* factory,
                          IWICBitmapSource* source,
                          std::vector<uint8_t>* out_png) {
  if (!factory || !source || !out_png) return false;

  ComPtr<IStream> mem_stream;
  if (FAILED(::CreateStreamOnHGlobal(nullptr, TRUE, &mem_stream))) {
    return false;
  }

  ComPtr<IWICBitmapEncoder> encoder;
  if (FAILED(factory->CreateEncoder(GUID_ContainerFormatPng, nullptr,
                                    &encoder))) {
    return false;
  }
  if (FAILED(encoder->Initialize(mem_stream.Get(),
                                 WICBitmapEncoderNoCache))) {
    return false;
  }

  ComPtr<IWICBitmapFrameEncode> frame;
  ComPtr<IPropertyBag2> props;
  if (FAILED(encoder->CreateNewFrame(&frame, &props))) {
    return false;
  }
  if (FAILED(frame->Initialize(props.Get()))) {
    return false;
  }
  if (FAILED(frame->WriteSource(source, nullptr))) {
    return false;
  }
  if (FAILED(frame->Commit())) {
    return false;
  }
  if (FAILED(encoder->Commit())) {
    return false;
  }

  HGLOBAL hglobal = nullptr;
  if (FAILED(::GetHGlobalFromStream(mem_stream.Get(), &hglobal)) || !hglobal) {
    return false;
  }

  STATSTG stat{};
  if (FAILED(mem_stream->Stat(&stat, STATFLAG_NONAME))) {
    return false;
  }
  const size_t size = static_cast<size_t>(stat.cbSize.QuadPart);
  if (size == 0) return false;

  const void* locked = ::GlobalLock(hglobal);
  if (!locked) return false;
  out_png->assign(static_cast<const uint8_t*>(locked),
                  static_cast<const uint8_t*>(locked) + size);
  ::GlobalUnlock(hglobal);
  return true;
}

bool ConvertDibBytesToPng(const uint8_t* dib_data,
                          size_t dib_size,
                          std::vector<uint8_t>* out_png) {
  if (!dib_data || dib_size < sizeof(BITMAPINFOHEADER) || !out_png) {
    return false;
  }

  BITMAPINFOHEADER header{};
  std::memcpy(&header, dib_data, sizeof(BITMAPINFOHEADER));
  if (header.biSize < sizeof(BITMAPINFOHEADER) || header.biSize > dib_size) {
    return false;
  }

  uint32_t palette_bytes = 0;
  if (header.biClrUsed > 0) {
    palette_bytes = header.biClrUsed * 4U;
  } else if (header.biBitCount <= 8) {
    palette_bytes = (1U << header.biBitCount) * 4U;
  } else if (header.biCompression == BI_BITFIELDS &&
             header.biSize == sizeof(BITMAPINFOHEADER)) {
    palette_bytes = 12U;
  }

  const size_t bmp_size = sizeof(BITMAPFILEHEADER) + dib_size;
  if (bmp_size > 0x7FFFFFFFU) return false;

  HGLOBAL hmem = ::GlobalAlloc(GMEM_MOVEABLE, bmp_size);
  if (!hmem) return false;
  auto* dst = static_cast<uint8_t*>(::GlobalLock(hmem));
  if (!dst) {
    ::GlobalFree(hmem);
    return false;
  }

  BITMAPFILEHEADER file_header{};
  file_header.bfType = 0x4D42;  // 'BM'
  file_header.bfSize = static_cast<DWORD>(bmp_size);
  file_header.bfOffBits =
      static_cast<DWORD>(sizeof(BITMAPFILEHEADER) + header.biSize +
                         palette_bytes);
  std::memcpy(dst, &file_header, sizeof(BITMAPFILEHEADER));
  std::memcpy(dst + sizeof(BITMAPFILEHEADER), dib_data, dib_size);
  ::GlobalUnlock(hmem);

  ComPtr<IStream> bmp_stream;
  if (FAILED(::CreateStreamOnHGlobal(hmem, TRUE, &bmp_stream))) {
    ::GlobalFree(hmem);
    return false;
  }

  ComPtr<IWICImagingFactory> factory;
  if (FAILED(::CoCreateInstance(CLSID_WICImagingFactory, nullptr,
                                CLSCTX_INPROC_SERVER,
                                IID_PPV_ARGS(&factory)))) {
    return false;
  }

  ComPtr<IWICBitmapDecoder> decoder;
  if (FAILED(factory->CreateDecoderFromStream(
          bmp_stream.Get(), nullptr, WICDecodeMetadataCacheOnLoad, &decoder))) {
    return false;
  }

  ComPtr<IWICBitmapFrameDecode> decoded_frame;
  if (FAILED(decoder->GetFrame(0, &decoded_frame))) {
    return false;
  }

  return EncodeWicSourceToPng(factory.Get(), decoded_frame.Get(), out_png);
}

bool ConvertHBitmapToPng(HBITMAP hbitmap, std::vector<uint8_t>* out_png) {
  if (!hbitmap || !out_png) return false;

  ComPtr<IWICImagingFactory> factory;
  if (FAILED(::CoCreateInstance(CLSID_WICImagingFactory, nullptr,
                                CLSCTX_INPROC_SERVER,
                                IID_PPV_ARGS(&factory)))) {
    return false;
  }

  ComPtr<IWICBitmap> wic_bitmap;
  if (FAILED(factory->CreateBitmapFromHBITMAP(hbitmap, nullptr,
                                              WICBitmapUseAlpha,
                                              &wic_bitmap))) {
    return false;
  }

  return EncodeWicSourceToPng(factory.Get(), wic_bitmap.Get(), out_png);
}

}  // namespace

class DesktopDropTarget final : public IDropTarget {
 public:
  explicit DesktopDropTarget(DesktopTransferHelper* owner) : owner_(owner) {}

  void Detach() { owner_ = nullptr; }

  // IUnknown:
  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID riid,
                                           void** object) override {
    if (!object) return E_POINTER;
    if (riid == IID_IUnknown || riid == IID_IDropTarget) {
      *object = static_cast<IDropTarget*>(this);
      AddRef();
      return S_OK;
    }
    *object = nullptr;
    return E_NOINTERFACE;
  }

  ULONG STDMETHODCALLTYPE AddRef() override {
    return static_cast<ULONG>(++ref_count_);
  }

  ULONG STDMETHODCALLTYPE Release() override {
    const ULONG next = static_cast<ULONG>(--ref_count_);
    if (next == 0) {
      delete this;
    }
    return next;
  }

  // IDropTarget:
  HRESULT STDMETHODCALLTYPE DragEnter(IDataObject* data_object,
                                      DWORD /*key_state*/,
                                      POINTL /*pt*/,
                                      DWORD* effect) override {
    has_files_ = SupportsFileDrop(data_object);
    if (effect) {
      *effect = has_files_ ? DROPEFFECT_COPY : DROPEFFECT_NONE;
    }
    if (has_files_ && owner_) {
      owner_->NotifyDragEntered();
    }
    return S_OK;
  }

  HRESULT STDMETHODCALLTYPE DragOver(DWORD /*key_state*/,
                                     POINTL /*pt*/,
                                     DWORD* effect) override {
    if (effect) {
      *effect = has_files_ ? DROPEFFECT_COPY : DROPEFFECT_NONE;
    }
    return S_OK;
  }

  HRESULT STDMETHODCALLTYPE DragLeave() override {
    if (has_files_ && owner_) {
      owner_->NotifyDragExited();
    }
    has_files_ = false;
    return S_OK;
  }

  HRESULT STDMETHODCALLTYPE Drop(IDataObject* data_object,
                                 DWORD /*key_state*/,
                                 POINTL /*pt*/,
                                 DWORD* effect) override {
    const bool accepted = has_files_ && data_object != nullptr;
    has_files_ = false;

    if (!accepted) {
      if (effect) *effect = DROPEFFECT_NONE;
      if (owner_) owner_->NotifyDragExited();
      return S_OK;
    }

    FORMATETC fmt{CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL};
    STGMEDIUM medium{};
    std::vector<std::string> paths;
    if (SUCCEEDED(data_object->GetData(&fmt, &medium))) {
      if (medium.tymed == TYMED_HGLOBAL && medium.hGlobal != nullptr) {
        auto* hdrop = reinterpret_cast<HDROP>(::GlobalLock(medium.hGlobal));
        if (hdrop) {
          paths = ExtractDropFilePaths(hdrop);
          ::GlobalUnlock(medium.hGlobal);
        }
      }
      ::ReleaseStgMedium(&medium);
    }

    if (effect) {
      *effect = paths.empty() ? DROPEFFECT_NONE : DROPEFFECT_COPY;
    }
    if (owner_) {
      if (paths.empty()) {
        owner_->NotifyDragExited();
      } else {
        owner_->NotifyFilesDropped(paths);
      }
    }
    return S_OK;
  }

 private:
  static bool SupportsFileDrop(IDataObject* data_object) {
    if (!data_object) return false;
    FORMATETC fmt{CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL};
    return data_object->QueryGetData(&fmt) == S_OK;
  }

  std::atomic<LONG> ref_count_{1};
  DesktopTransferHelper* owner_ = nullptr;
  bool has_files_ = false;
};

DesktopTransferHelper::DesktopTransferHelper(
    HWND target_hwnd,
    flutter::BinaryMessenger* messenger)
    : target_hwnd_(target_hwnd) {
  if (messenger) {
    channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
        messenger, "me.huanmeng.lumenflow/desktop_transfer",
        &flutter::StandardMethodCodec::GetInstance());
    channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          this->HandleMethodCall(call, std::move(result));
        });
  }

  const HRESULT ole_hr = ::OleInitialize(nullptr);
  if (SUCCEEDED(ole_hr)) {
    ole_initialized_ = true;
  }

  if (target_hwnd_ && ole_initialized_) {
    drop_target_ = new DesktopDropTarget(this);
    if (SUCCEEDED(::RegisterDragDrop(target_hwnd_, drop_target_))) {
      drop_registered_ = true;
    } else {
      drop_target_->Release();
      drop_target_ = nullptr;
    }
  }
}

DesktopTransferHelper::~DesktopTransferHelper() {
  if (channel_) {
    channel_->SetMethodCallHandler(nullptr);
    channel_.reset();
  }
  if (drop_registered_ && target_hwnd_) {
    ::RevokeDragDrop(target_hwnd_);
    drop_registered_ = false;
  }
  if (drop_target_) {
    drop_target_->Detach();
    drop_target_->Release();
    drop_target_ = nullptr;
  }
  if (ole_initialized_) {
    ::OleUninitialize();
    ole_initialized_ = false;
  }
}

void DesktopTransferHelper::NotifyDragEntered() {
  if (!channel_) return;
  channel_->InvokeMethod("onDragEntered", nullptr);
}

void DesktopTransferHelper::NotifyDragExited() {
  if (!channel_) return;
  channel_->InvokeMethod("onDragExited", nullptr);
}

void DesktopTransferHelper::NotifyFilesDropped(
    const std::vector<std::string>& paths) {
  if (!channel_ || paths.empty()) return;
  flutter::EncodableList list;
  list.reserve(paths.size());
  for (const auto& path : paths) {
    list.emplace_back(path);
  }
  channel_->InvokeMethod(
      "onFilesDropped",
      std::make_unique<flutter::EncodableValue>(std::move(list)));
}

void DesktopTransferHelper::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "readClipboardAttachments") {
    result->Success(ReadClipboardAttachments());
    return;
  }
  result->NotImplemented();
}

flutter::EncodableValue DesktopTransferHelper::ReadClipboardAttachments() {
  bool opened = false;
  for (int attempt = 0; attempt < 3; ++attempt) {
    if (::OpenClipboard(target_hwnd_)) {
      opened = true;
      break;
    }
    ::Sleep(10);
  }
  if (!opened) {
    return flutter::EncodableValue();
  }

  struct ClipboardCloser {
    ~ClipboardCloser() { ::CloseClipboard(); }
  } closer;

  // 1. Prefer Explorer-copied file paths to preserve original names and data.
  if (::IsClipboardFormatAvailable(CF_HDROP)) {
    HANDLE handle = ::GetClipboardData(CF_HDROP);
    if (handle) {
      auto* hdrop = reinterpret_cast<HDROP>(::GlobalLock(handle));
      if (hdrop) {
        const auto paths = ExtractDropFilePaths(hdrop);
        ::GlobalUnlock(handle);
        if (!paths.empty()) {
          flutter::EncodableList file_list;
          file_list.reserve(paths.size());
          for (const auto& path : paths) {
            file_list.emplace_back(path);
          }
          flutter::EncodableMap map;
          map[flutter::EncodableValue("files")] =
              flutter::EncodableValue(std::move(file_list));
          return flutter::EncodableValue(std::move(map));
        }
      }
    }
  }

  // 2. Check registered PNG clipboard format (preserves alpha channel).
  const UINT png_format = ::RegisterClipboardFormatW(L"PNG");
  if (png_format != 0 && ::IsClipboardFormatAvailable(png_format)) {
    HANDLE handle = ::GetClipboardData(png_format);
    if (handle) {
      const size_t size = ::GlobalSize(handle);
      const void* data = ::GlobalLock(handle);
      if (data && size > 0) {
        std::vector<uint8_t> bytes(static_cast<const uint8_t*>(data),
                                   static_cast<const uint8_t*>(data) + size);
        ::GlobalUnlock(handle);
        flutter::EncodableMap map;
        map[flutter::EncodableValue("imageBytes")] =
            flutter::EncodableValue(std::move(bytes));
        map[flutter::EncodableValue("imageExtension")] =
            flutter::EncodableValue("png");
        return flutter::EncodableValue(std::move(map));
      }
      if (data) {
        ::GlobalUnlock(handle);
      }
    }
  }

  // 3. Read CF_DIBV5 / CF_DIB (Snipping Tool / PrintScreen) and encode to PNG.
  for (UINT dib_format : {CF_DIBV5, CF_DIB}) {
    if (!::IsClipboardFormatAvailable(dib_format)) continue;
    HANDLE handle = ::GetClipboardData(dib_format);
    if (!handle) continue;
    const size_t size = ::GlobalSize(handle);
    const void* data = ::GlobalLock(handle);
    if (data && size >= sizeof(BITMAPINFOHEADER)) {
      std::vector<uint8_t> raw_dib(static_cast<const uint8_t*>(data),
                                   static_cast<const uint8_t*>(data) + size);
      ::GlobalUnlock(handle);
      std::vector<uint8_t> png_bytes;
      if (ConvertDibBytesToPng(raw_dib.data(), raw_dib.size(), &png_bytes) &&
          !png_bytes.empty()) {
        flutter::EncodableMap map;
        map[flutter::EncodableValue("imageBytes")] =
            flutter::EncodableValue(std::move(png_bytes));
        map[flutter::EncodableValue("imageExtension")] =
            flutter::EncodableValue("png");
        return flutter::EncodableValue(std::move(map));
      }
    } else if (data) {
      ::GlobalUnlock(handle);
    }
  }

  // 4. Fallback to CF_BITMAP encoded to PNG via WIC.
  if (::IsClipboardFormatAvailable(CF_BITMAP)) {
    auto hbitmap = reinterpret_cast<HBITMAP>(::GetClipboardData(CF_BITMAP));
    std::vector<uint8_t> png_bytes;
    if (hbitmap && ConvertHBitmapToPng(hbitmap, &png_bytes) &&
        !png_bytes.empty()) {
      flutter::EncodableMap map;
      map[flutter::EncodableValue("imageBytes")] =
          flutter::EncodableValue(std::move(png_bytes));
      map[flutter::EncodableValue("imageExtension")] =
          flutter::EncodableValue("png");
      return flutter::EncodableValue(std::move(map));
    }
  }

  return flutter::EncodableValue();
}

#ifndef RUNNER_DESKTOP_TRANSFER_HELPER_H_
#define RUNNER_DESKTOP_TRANSFER_HELPER_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <memory>
#include <string>
#include <vector>

class DesktopDropTarget;

// Native Windows bridge for clipboard image/file reading and OLE file drops.
class DesktopTransferHelper {
 public:
  DesktopTransferHelper(HWND target_hwnd, flutter::BinaryMessenger* messenger);
  ~DesktopTransferHelper();

  DesktopTransferHelper(const DesktopTransferHelper&) = delete;
  DesktopTransferHelper& operator=(const DesktopTransferHelper&) = delete;

  void NotifyDragEntered();
  void NotifyDragExited();
  void NotifyFilesDropped(const std::vector<std::string>& paths);

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  flutter::EncodableValue ReadClipboardAttachments();

  HWND target_hwnd_ = nullptr;
  bool ole_initialized_ = false;
  bool drop_registered_ = false;
  DesktopDropTarget* drop_target_ = nullptr;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

#endif  // RUNNER_DESKTOP_TRANSFER_HELPER_H_

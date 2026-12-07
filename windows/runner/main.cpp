#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter_windows.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  // Create the window centered at the target desktop size (1120x760) upfront
  // so ANGLE/EGL does not destroy and recreate the swapchain on startup.
  constexpr unsigned int kInitialWidth = 1120;
  constexpr unsigned int kInitialHeight = 760;
  unsigned int origin_x = 100;
  unsigned int origin_y = 80;
  RECT work_area{};
  if (::SystemParametersInfo(SPI_GETWORKAREA, 0, &work_area, 0)) {
    const POINT pt = {work_area.left, work_area.top};
    HMONITOR monitor = ::MonitorFromPoint(pt, MONITOR_DEFAULTTOPRIMARY);
    UINT dpi = FlutterDesktopGetDpiForMonitor(monitor);
    double scale = dpi > 0 ? (dpi / 96.0) : 1.0;
    int work_w = static_cast<int>((work_area.right - work_area.left) / scale);
    int work_h = static_cast<int>((work_area.bottom - work_area.top) / scale);
    int centered_x =
        static_cast<int>(work_area.left / scale) +
        (work_w > static_cast<int>(kInitialWidth)
             ? (work_w - static_cast<int>(kInitialWidth)) / 2
             : 0);
    int centered_y =
        static_cast<int>(work_area.top / scale) +
        (work_h > static_cast<int>(kInitialHeight)
             ? (work_h - static_cast<int>(kInitialHeight)) / 2
             : 0);
    origin_x = centered_x > 0 ? static_cast<unsigned int>(centered_x) : 0;
    origin_y = centered_y > 0 ? static_cast<unsigned int>(centered_y) : 0;
  }
  Win32Window::Point origin(origin_x, origin_y);
  Win32Window::Size size(kInitialWidth, kInitialHeight);
  if (!window.Create(L"LumenFlow", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}

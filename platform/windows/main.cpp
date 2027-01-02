// The window of the app on Windows.
#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter_windows.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Only once at a time: two windows would write over each other's family file.
  ::CreateMutexW(nullptr, TRUE, L"Local\\today.knowingjesus.FamilyAgenda");
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    HWND other = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"KJT Family Agenda");
    if (other) {
      if (::IsIconic(other)) ::ShowWindow(other, SW_RESTORE);
      ::SetForegroundWindow(other);
    }
    return EXIT_SUCCESS;
  }

  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");
  project.set_dart_entrypoint_arguments(GetCommandLineArguments());

  // In the middle of the screen, never larger than it.
  MONITORINFO info = {sizeof(info)};
  HMONITOR monitor = ::MonitorFromPoint({0, 0}, MONITOR_DEFAULTTOPRIMARY);
  ::GetMonitorInfoW(monitor, &info);
  double scale = FlutterDesktopGetDpiForMonitor(monitor) / 96.0;
  int room_w = static_cast<int>((info.rcWork.right - info.rcWork.left) / scale);
  int room_h = static_cast<int>((info.rcWork.bottom - info.rcWork.top) / scale);
  int w = room_w * 9 / 10 < 1060 ? room_w * 9 / 10 : 1060;
  int h = room_h * 9 / 10 < 820 ? room_h * 9 / 10 : 820;
  int x = static_cast<int>(info.rcWork.left / scale) + (room_w - w) / 2;
  int y = static_cast<int>(info.rcWork.top / scale) + (room_h - h) / 2;

  FlutterWindow window(project);
  Win32Window::Point origin(x > 0 ? x : 0, y > 0 ? y : 0);
  Win32Window::Size size(w, h);
  if (!window.Create(L"KJT Family Agenda", origin, size)) {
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

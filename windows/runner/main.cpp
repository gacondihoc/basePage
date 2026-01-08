#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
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

  HANDLE hMutex = CreateMutex(NULL, TRUE, L"com.sportvision.unique.mutex");

  if (GetLastError() == ERROR_ALREADY_EXISTS) {
    HWND hwndExisting = FindWindow(L"FLUTTER_RUNNER_WIN32_WINDOW", L"sport_vision");
  if (hwndExisting) {
    if (IsIconic(hwndExisting)) {
      ShowWindow(hwndExisting, SW_RESTORE);
    }
      SetForegroundWindow(hwndExisting);
    }
    CloseHandle(hMutex);
    return 0;
  }
  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  int screenWidth = GetSystemMetrics(SM_CXSCREEN);
  int screenHeight = GetSystemMetrics(SM_CYSCREEN);

  Win32Window::Point origin(0, 0);
  Win32Window::Size size(screenWidth, screenHeight);
  if (!window.Create(L"sport_vision", origin, size)) {
    CloseHandle(hMutex);
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ReleaseMutex(hMutex);
  CloseHandle(hMutex);

  ::CoUninitialize();
  return EXIT_SUCCESS;
}

"""Names, and the smallest size of the window, in the Windows project."""
import re


def change(f, *pairs):
    s = open(f, encoding='utf-8').read()
    for a, b in pairs:
        s, n = re.subn(a, lambda m: b, s)
        assert n == 1, (f, a, n)
    open(f, 'w', encoding='utf-8', newline='\n').write(s)


change('windows/CMakeLists.txt', (r'set\(BINARY_NAME "[^"]*"\)', 'set(BINARY_NAME "KJTFamilyAgenda")'))
# The family is kept in a folder named after the company and the product: never change these two.
change('windows/runner/Runner.rc',
       (r'VALUE "CompanyName", "[^"]*"', 'VALUE "CompanyName", "Knowing Jesus Today"'),
       (r'VALUE "ProductName", "[^"]*"', 'VALUE "ProductName", "KJT Family Agenda"'),
       (r'VALUE "FileDescription", "[^"]*"', 'VALUE "FileDescription", "KJT Family Agenda"'),
       (r'VALUE "InternalName", "[^"]*"', 'VALUE "InternalName", "KJTFamilyAgenda"'),
       (r'VALUE "OriginalFilename", "[^"]*"', 'VALUE "OriginalFilename", "KJTFamilyAgenda.exe"'),
       (r'VALUE "LegalCopyright", "[^"]*"', 'VALUE "LegalCopyright", "Copyright 2026 The KJT team, Knowing Jesus Today."'))
change('windows/runner/flutter_window.cpp', (r'  // Give Flutter, including plugins, an opportunity', '''  if (message == WM_GETMINMAXINFO) {
    int dpi = static_cast<int>(FlutterDesktopGetDpiForHWND(hwnd));
    auto* limits = reinterpret_cast<MINMAXINFO*>(lparam);
    limits->ptMinTrackSize.x = 400 * dpi / 96;
    limits->ptMinTrackSize.y = 560 * dpi / 96;
    return 0;
  }
  // Give Flutter, including plugins, an opportunity'''), (r'#include <optional>', '#include <flutter_windows.h>\n\n#include <optional>'))

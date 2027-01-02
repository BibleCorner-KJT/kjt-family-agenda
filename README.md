# KJT Family Agenda™

*by Knowing Jesus Today*

One home. One plan. More time together.

A calm, private helper for the family home: what to do today and this week, what to buy, homework and chores.
Native and open source, for Android, Linux PCs, Linux phones, Windows and Mac. No ads, no account, no tracking.
In English, Arabic, French and Spanish.

- **Android:** [download](https://raw.githubusercontent.com/BibleCorner-KJT/kjt-family-agenda/releases/KJT-Family-Agenda-android.apk)
- **Linux:** [install](https://biblecorner-kjt.github.io/kjt-family-agenda/kjt-family-agenda.flatpakref)
- **Windows** (10 or 11): [download](https://raw.githubusercontent.com/BibleCorner-KJT/kjt-family-agenda/releases/KJT-Family-Agenda-windows.exe). Windows does not know the app yet; if it asks the first time, choose More info, then Run anyway.
- **Mac** (macOS 12 or newer): [download](https://raw.githubusercontent.com/BibleCorner-KJT/kjt-family-agenda/releases/KJT-Family-Agenda-mac.dmg). The first time, allow it in System Settings › Privacy & Security.

New versions come by themselves.

## The code

One app in Dart, made with Flutter 3.47.9.

- `lib/` the app; `lib/locks.dart` and `lib/vault.dart` lock what is saved and what is shared
- `platform/` what Android, Windows and Mac need of their own; `flatpak/` the same for Linux
- `test/` the checks; `tool/` builds the projects; `tool/ci/` how we build and try every version

To build it yourself: `tool/prepare.sh`, then `flutter build apk` or `flutter build linux`.
On a Mac: `tool/prepare_mac.sh`, then `flutter build macos`. On Windows, in Git Bash: `tool/build_windows.sh out` after `tool/prepare_windows.sh`.
Our signing keys are not here and never will be.

## Licence

Copyright (C) 2026-2027 The KJT team, Knowing Jesus Today (knowingjesus.today). GPL-2.0-or-later, see [LICENSE](LICENSE) and [NOTICE](NOTICE).

The code is free to use. The KJT names and logos are not.

Texts, translations, icons, music, pictures and data from others keep their own licences.

**Pictures and letters**

- Noto Emoji (Google): Apache License 2.0
- flag-icons (Panayiotis Lipiridis): MIT License
- Material Icons (Google): Apache License 2.0
- Nunito, Noto Sans, Noto Sans Arabic: SIL Open Font License 1.1

**Bible verses**

- King James Version: Public domain
- Van Dyck, 1865 (العربية): Public domain
- Reina-Valera, 1909 (Español): Public domain
- Louis Segond, 1910 (Français): Public domain

**Code in the app**

- Flutter, Dart (Google): BSD 3-Clause License
- camera, file_selector, path_provider, url_launcher, intl, ffi: BSD 3-Clause License
- cryptography, zxing_lib, charset, clock: Apache License 2.0
- dbus (Linux): Mozilla Public License 2.0
- xml, petitparser (Linux): MIT License
- AndroidX, CameraX, Kotlin, Guava, ReLinker (Android): Apache License 2.0
- libyuv (Android): BSD 3-Clause License
- Visual C++ Runtime (Windows): Microsoft Software License Terms
- Inno Setup (Windows): Inno Setup License

The translations, the faces, some of the small pictures and the app icon were made by the KJT team. There is no music in this app.
A changed version needs its own name and icon, see [TRADEMARK.md](TRADEMARK.md).
Found a weakness? See [SECURITY.md](SECURITY.md).

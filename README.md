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
The code is free for everybody. The name, the KJT name and the icon are not: a changed version needs its own name and icon. See [TRADEMARK.md](TRADEMARK.md).
Found a weakness? See [SECURITY.md](SECURITY.md).

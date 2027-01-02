#!/usr/bin/env bash
# Lets Flutter create its standard Windows project, then puts our own files on top. Needs Windows with Visual Studio.
set -e
cd "$(dirname "$0")/.."
flutter create . --org today.knowingjesus --project-name family_agenda --platforms windows --no-pub
rm -f test/widget_test.dart
cp platform/windows/main.cpp windows/runner/main.cpp; cp platform/windows/app_icon.ico windows/runner/resources/app_icon.ico
python tool/windows_project.py
flutter pub get

#!/usr/bin/env bash
# Lets Flutter create its standard Mac project, then puts our own files on top. Needs a Mac with Xcode.
set -e
cd "$(dirname "$0")/.."
flutter create . --org today.knowingjesus --project-name family_agenda --platforms macos --no-pub
rm -f test/widget_test.dart
cp platform/macos/*.swift platform/macos/PrivacyInfo.xcprivacy macos/Runner/
sed -i '' -e 's/today\.knowingjesus\.familyAgenda/today.knowingjesus.FamilyAgenda/g' macos/Runner.xcodeproj/project.pbxproj macos/Runner/Configs/AppInfo.xcconfig
grep -q today.knowingjesus.FamilyAgenda macos/Runner/Configs/AppInfo.xcconfig
for S in 16 32 64 128 256 512 1024; do sips -z $S $S platform/macos/icon.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_$S.png > /dev/null; done
sed -i '' -e 's/^PRODUCT_NAME = .*/PRODUCT_NAME = FamilyAgenda/' -e 's/^PRODUCT_COPYRIGHT = .*/PRODUCT_COPYRIGHT = Copyright © 2026 The KJT team, Knowing Jesus Today./' macos/Runner/Configs/AppInfo.xcconfig
sed -i '' -e 's/family_agenda\.app/FamilyAgenda.app/g' -e 's#MacOS/family_agenda#MacOS/FamilyAgenda#g' macos/Runner.xcodeproj/project.pbxproj macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme
sed -i '' -e 's/APP_NAME/Family Agenda/g' macos/Runner/Base.lproj/MainMenu.xib
# Nobody may look into the finished app with a debugger.
echo 'CODE_SIGN_INJECT_BASE_ENTITLEMENTS = NO' >> macos/Runner/Configs/Release.xcconfig
python3 tool/mac_project.py
flutter pub get

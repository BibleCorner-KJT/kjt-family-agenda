#!/usr/bin/env bash
# Lets Flutter create its standard project files, then puts our own on top.
# Mac and Windows have their own: prepare_mac.sh and prepare_windows.sh.
set -e
cd "$(dirname "$0")/.."
flutter create . --org today.knowingjesus --project-name family_agenda --platforms android,linux --no-pub
rm -f test/widget_test.dart
rm -rf android/app/src/main/res android/app/src/main/kotlin
cp -r platform/android/. android/
sed -i 's/set(APPLICATION_ID "[^"]*")/set(APPLICATION_ID "today.knowingjesus.FamilyAgenda")/' linux/CMakeLists.txt
grep -rl '"family_agenda"' linux/runner | xargs -r sed -i 's/title(\(.*\), "family_agenda")/title(\1, "KJT Family Agenda")/'
flutter pub get
cat >> android/app/build.gradle.kts <<'G'

android {
    packaging {
        jniLibs {
            useLegacyPackaging = true
            if (System.getenv("PHONES_ONLY") != null) excludes += setOf("lib/x86_64/**", "lib/x86/**")
        }
    }
    // The finished file is signed later with the permanent key, which is never here.
}
G

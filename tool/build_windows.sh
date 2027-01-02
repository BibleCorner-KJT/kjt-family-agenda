#!/usr/bin/env bash
# build_windows.sh <folder for the installer> [flutter options]: the finished app and its installer.
set -e
cd "$(dirname "$0")/.."
OUT=$1; shift
V=$(sed -n 's/^version: \(.*\)+.*/\1/p' pubspec.yaml)
flutter build windows --release "$@"
R=build/windows/x64/runner/Release
# Windows does not always have these three files of Microsoft; the app brings them along.
VS=$("/c/Program Files (x86)/Microsoft Visual Studio/Installer/vswhere.exe" -latest -products '*' -property installationPath | tr -d '\r')
CRT=$(ls -d "$(cygpath "$VS")"/VC/Redist/MSVC/*/x64/Microsoft.VC*.CRT | sort -V | tail -1)
cp "$CRT"/{msvcp140,vcruntime140,vcruntime140_1}.dll $R/
mkdir -p "$OUT"
ISCC="/c/Program Files (x86)/Inno Setup 6/ISCC.exe"
[ -f "$ISCC" ] || choco install innosetup -y --no-progress
MSYS2_ARG_CONV_EXCL='*' "$ISCC" /Qp "/DVersion=$V" "/DFiles=$(cygpath -w "$PWD/$R")" "/DOut=$(cygpath -w "$(cd "$OUT" && pwd)")" "$(cygpath -w "$PWD/platform/windows/setup.iss")"

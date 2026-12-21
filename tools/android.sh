#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
curl -fsSL --retry 4 https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip -o sdk.zip
echo 'c71a5ad028f8cd0ed744b0876beb0007f93d082a7ba3e215685bb2b6420da9d3  sdk.zip' | sha256sum -c -
unzip -q sdk.zip
mkdir -p "$ANDROID_HOME/cmdline-tools"
mv cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
yes | sdkmanager --licenses >/dev/null || test "${PIPESTATUS[1]}" = 0
sdkmanager --sdk_root="$ANDROID_HOME" platform-tools 'platforms;android-35' 'build-tools;36.0.0' \
  'cmake;3.22.1' 'ndk;27.1.12297006' emulator 'system-images;android-34;google_apis;x86_64' </dev/null

curl -fsSL --retry 4 https://raw.githubusercontent.com/gradle/gradle/v9.9.4/gradle/wrapper/gradle-wrapper.jar -o gradle-wrapper.jar
echo '621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8  gradle-wrapper.jar' | sha256sum -c -
cp /tools/gradle-wrapper.properties .
java -jar gradle-wrapper.jar --version

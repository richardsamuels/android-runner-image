#!/usr/bin/env bash
set -euo pipefail
test "$(id -u)" = 1001
test -x /home/runner/run.sh
test -w "$ANDROID_HOME"
test -s "$ANDROID_HOME/platforms/android-35/android.jar"
test -s "$ANDROID_HOME/system-images/android-34/google_apis/x86_64/system.img"
test -x "$ANDROID_HOME/ndk/27.1.12297006/ndk-build"
"$ANDROID_HOME/cmake/3.22.1/bin/cmake" --version
java -version
adb version
aapt2 version
apksigner version
emulator -version
"$GRADLE_USER_HOME"/wrapper/dists/gradle-9.9.4-bin/*/gradle-9.9.4/bin/gradle --offline --version
node --version
npm --version
gh --version
kubectl version --client
kubeconform -v
uv --version
python3 -c 'import yaml, jwt, cryptography'
docker buildx version
qemu-img info "$FLATCAR_IMAGE"
qemu-system-x86_64 -accel help | grep -w tcg

#!/bin/bash
# Builds the wait and its control, and runs both on a connected arm64 Android with Android's own app filter on.
#   ANDROID_NDK_HOME=... ./run.sh        blood on PATH; `adb root` has to work (an emulator image without Google Play)
# Android 9 to 14: `wait` ends with 159 (SIGSYS) on 0.0.19 and dev, and finishes with the fix. `control` always finishes.
set -e
cd "$(dirname "$0")"
cc=$(ls "$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin/aarch64-linux-android28-clang)
for name in wait control; do (cd $name && blood build wait --target android-arm64 --emit cdylib -o ../lib$name.so); done
"$cc" as_app.c -o as_app && "$cc" wait.c -o wait-bin
adb root >/dev/null; adb wait-for-device
adb push as_app libwait.so libcontrol.so /data/local/tmp/ >/dev/null; adb push wait-bin /data/local/tmp/wait >/dev/null
adb shell 'getprop ro.build.version.release; cd /data/local/tmp
for lib in control wait; do echo "== $lib, as an app"; ./as_app ./wait ./lib$lib.so; echo "exit $?"; done'

#!/bin/bash
# What the recording shows. Every line is a real command on the emulated Android 9 phone.
export PS=; M=$HOME/mobile; phone() { timeout 60 $M/bin/adb shell "cd /data/local/tmp; $*" 2>&1; }
say() { printf '\n\033[1;36m# %s\033[0m\n' "$1"; sleep 1.8; }
run() { printf '\033[1;32m$\033[0m %s\n' "$1"; sleep 0.8; eval "$1"; sleep 1.6; }
clear
say "Blood on Android 9 to 14: std.sys.Poll.wait with a timeout kills the app"
run "sed -n '3,16p' wait/src/lib.blood"
say "An arm64 Android 9 phone: its own kernel and C library"
run "phone 'getprop ro.build.version.release; uname -rm'"
say "Without Android's app filter, the wait works (dev, 186a8cb)"
run "phone './wait ./libwait-dev.so'"
say "With Android's own app filter on (set_app_seccomp_filter, as zygote does)"
run "phone './as_app ./wait ./libwait-0.0.19.so; echo exit \$?'"
run "phone './as_app ./wait ./libwait-dev.so; echo exit \$?'"
say "159 = 128 + 31, SIGSYS. The control asks the same poller not to wait, and lives:"
run "phone './as_app ./wait ./libwait-control.so; echo exit \$?'"
say "So does the timed wait with the fix"
run "phone './as_app ./wait ./libwait-fix.so; echo exit \$?'"
sleep 3

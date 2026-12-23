# `std.sys.Poll.wait` with a timeout kills an app on Android 9 to 14

The proof for an issue on [anomalyco/blood](https://github.com/anomalyco/blood), and the fix is on the branch [`android-poll-wait`](https://github.com/OxFrancesco/blood/tree/android-poll-wait).

![The recording](demo.gif)

- `run.sh` builds `wait` (the fault) and `control` (the same poller, asked not to wait) and runs both with Android's own app filter on. It needs Blood, an NDK, and an arm64 Android on `adb` where `adb root` works, such as an emulator image without Google Play.
- `as_app.c` puts the filter on with the system's own `set_app_seccomp_filter()`, the function zygote calls for every app.
- `demo.sh` is what the recording ran. `demo.mp4` is the same recording as a video, `end.png` its last frame.
- `repeats.txt` is 20 runs with the fix, all finished, and 5 without it, all killed. Those 5 say 158 because Android 9's `timeout` prints one less than the shell for a signal; run directly it is 159, 128 + 31 (`SIGSYS`).

`demo.sh` and `repeats.txt` were made with builds of `dev` at 186a8cb, with and without the fix.

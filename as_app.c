// Puts on the system call filter Android gives every app, with Android's own set_app_seccomp_filter() (what zygote calls),
// then runs a program:  as_app PROGRAM ARGS...   Needs `adb root` (any emulator image without Google Play).
#include <dlfcn.h>
#include <stdbool.h>
#include <stdio.h>
#include <unistd.h>
int main(int argc, char **argv) {
    (void)argc;
    const char *libs[] = {"libseccomp_policy.so", "libandroid_runtime.so"};
    bool (*app)(void) = 0;
    for (int i = 0; i < 2 && !app; i++) {
        void *lib = dlopen(libs[i], RTLD_NOW);
        if (!lib) continue;
        app = (bool (*)(void))dlsym(lib, "set_app_seccomp_filter");
        if (!app) app = (bool (*)(void))dlsym(lib, "_Z22set_app_seccomp_filterv");
    }
    if (!app || !app()) { puts("no filter"); return 2; }
    execv(argv[1], argv + 1);
    perror("execv");
    return 2;
}

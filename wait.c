// Waits 20 ms, 1 ms and 1 us on a Blood poller: wait LIB
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <time.h>
int main(int c, char **v) {
    setvbuf(stdout, NULL, _IONBF, 0);
    void *h = dlopen(v[1], RTLD_NOW);
    if (!h) { puts(dlerror()); return 2; }
    int32_t (*wait_ns)(uint64_t) = (int32_t (*)(uint64_t))dlsym(h, "wait_ns");
    uint64_t each[] = {20000000, 1000000, 1000};
    for (int i = 0; i < 3; i++) {
        struct timespec a, b;
        printf("wait %7.3f ms: ", each[i] / 1e6);
        clock_gettime(CLOCK_MONOTONIC, &a);
        int32_t r = wait_ns(each[i]);
        clock_gettime(CLOCK_MONOTONIC, &b);
        printf("returned %d after %.3f ms\n", r, (b.tv_sec - a.tv_sec) * 1e3 + (b.tv_nsec - a.tv_nsec) / 1e6);
    }
    puts("ok");
}

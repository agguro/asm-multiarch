// Archive AVXAddArrays consumer, adapted from the AVX-512 example at
// https://www.physicsforums.com/insights/an-intro-to-avx-512-assembly-programming/
#include <iostream>
#include <sys/auxv.h>
#include <asm/hwcap.h>

extern "C" void AddArrays(float *, const float *, const float *);

int main() {
    if (!(getauxval(AT_HWCAP) & HWCAP_FP)) return 77;
#ifdef USE_NEON
    if (!(getauxval(AT_HWCAP) & HWCAP_ASIMD)) return 77;
#endif
    alignas(32) const float left[] = {1, 2, 3, 4, 5, 6, 7, 8};
    alignas(32) const float right[] = {1, 2, 3, 4, 5, 6, 7, 8};
    alignas(32) float dest[8];
    AddArrays(dest, left, right);
    for (float value : dest)
        std::cout << value << '\t';
    std::cout << std::endl;
}

# CMake and direct binutils

Use make and ./build/release/cmake-hello for the local Makefile. For the
original build-system lesson run make cmake-test or, for one configuration:

    cmake -S . -B build/cmake-Debug -DCMAKE_BUILD_TYPE=Debug
    cmake --build build/cmake-Debug
    ./build/cmake-Debug/hello

The output is "Hello world" and a newline, no exclamation mark. There are
no arguments. Exit status is zero on complete output, one on failure.

The archived CMakeLists and NASM source, review and staging use the same
increment-from-zero syscall setup. The Linux target now has explicit GNU
as and ld commands without compiler detection or CRT. The original Apple
Mach-O branch is not applicable to Linux ELF and remains in the archive.
Use distinct build directories for Debug and Release. Both CMake and Make
configurations passed output and error tests natively. Other Make targets:
debug, release, check, test, smoke, test-all, disasm, size and clean.

# Inspect the initial argument vector

Run make and ./build/release/subtree/arguments one two. The default counts
argv[0], reports argc 3, prints the program name and lists "one two "
with the subtree's trailing space. The alternate build:

    make VARIANT=archive
    ./build/release/archive/arguments one two

reports 2 and lists "one two" without the trailing space. An empty string
is an argument, unlike the NULL pointer terminating argv. The program
prints arguments literally; use only synthetic, nonsensitive inputs.
Exit zero on success or one on a returned write error.

The original NASM elf64 DWARF example and review copy used division and
one-byte writes. Their 20-byte count buffer lacked space for its NUL.
The subtree and staging implementations count the program and use reciprocal
[u64toa](../../../lib/conversion/README.md) and string lengths. Both PIE
variants now walk the initial stack without disturbing call alignment and
use [checked writes](../../../lib/io/README.md). Linux AMD64, no CRT.

Use make check, make test, make smoke, make debug, make release, make
size, make disasm or make clean. MODE and VARIANT have separate directories.
Make variants checked subtree → archive → subtree, release and DWARF.
Both passed seven cases covering empty and non-text arguments, embedded
spaces, multiple count digits and output failure in a temporary directory.

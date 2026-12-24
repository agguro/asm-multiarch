# Belgian ID card checksum

This educational example checks exactly 12 ASCII digits, including the two-
digit suffix. Supply only synthetic strings. The verdict concerns historical
arithmetic alone. It cannot establish real-world validity.

Compare the suffix to the raw remainder of the prefix. A zero remainder uses
00.

The NASM projects/modulo97 program and [x86 implementation](../../../../x86_64/examples/validation/beidcard/README.md)
supply the rule. Use the [command template](../mod97template/README.md)
for the argument conventions, private archive and exit codes.
Run `make` followed by
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/beidcard`
for usage. Append one synthetic argument to check it.
Usage preserves the original name beid.
`make -j4 test-all` also builds the basics aliases and DWARF versions.
Each selection passed 519 checks including 500 suffix cases, malformed
arguments, usage and output failure.

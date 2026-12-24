# Belgian Rijksregister number checksum

This educational example checks exactly 11 ASCII digits, including the two-
digit suffix. Supply only synthetic strings. The verdict concerns historical
arithmetic alone. It cannot establish real-world validity.

Compare the suffix to 97 minus the prefix remainder. A zero remainder uses
97. The original transforms the suffix and checks the rebuilt number. Reject
suffixes above 97 before the subtraction to prevent a borrow into the
prefix. On failure retry with 2000000000 added to the original prefix. x19
keeps the original value across the call.

The NASM projects/modulo97 program and [x86 implementation](../../../../x86_64/examples/validation/berrn/README.md)
supply the rule. Use the [command template](../mod97template/README.md)
for the argument conventions, private archive and exit codes.
Run `make` followed by
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/berrn`
for usage. Append one synthetic argument to check it.

`make -j4 test-all` also builds the basics aliases and DWARF versions.
Each selection passed 518 checks including 500 suffix cases, malformed
arguments, usage and output failure.

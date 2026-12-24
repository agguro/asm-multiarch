# Synthetic four-digit checksum

The [include](../../../include/validation/mod97.inc) follows the
NASM projects/modulo97 template and [x86 consumer](../../../../x86_64/examples/validation/mod97template/README.md).
Define check_number to consume a0 and return one in a1 on mismatch. Invoke
modulo_program with command, purpose, length and title. The scanner
returns the length in a0. The entry point reloads the argument pointer
for the parser. Each build links write_span and a private archive
of the [modulo97 library](../../../lib/modulo97/README.md).

Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/archive/mod97template 0101`.
The suffix 01 matches the raw remainder of 01. Use synthetic data only.
Usage and legal or illegal verdicts go to standard output with status
zero. A failed write returns one.

`make -j4 test-all` or `make variants` tests archive and basics
spellings and copyright lines in release and debug builds. Each
selection passed 511 checks including every suffix for five small
prefixes, malformed lengths and digits, usage and failed output.
Listings are local to each configuration. Host Callgrind profiling
of QEMU would measure the emulator and is omitted.

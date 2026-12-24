# Error detection and Hamming encoding

Use `make` for RV64GC Linux LP64D libecc.a and libecc.so under
build/release/default. Both are dependency-free GNU binutils builds.
These ports follow [the x86_64 module](../../../x86_64/lib/ecc/README.md).
The linked examples document archive origins, algorithms and clobbers.

* [parity and parity64](../../examples/ecc/calculateparity/README.md)
  return population modulo two in a0 for a quadword in a0.
* [checkparity, checkparitybit and checkparity63](../../examples/ecc/checkparitybit/README.md)
  check a low byte or a quadword in a0 against convention a1.
  A match returns a0 = 1. checkparity63 also predicts the bit in a1.
* [hamming84](../../examples/ecc/hammingcode/README.md) maps the low
  nibble of a0 to an extended byte in a0.

Run `make test-all` to check the six exports and exercise both linkages
with QEMU and the RISC-V 64 Linux loader in release and debug. Each probe
checks all byte values, eight lanes and two conventions against independent
population counts and parity equations. The probe alone needs write_span.

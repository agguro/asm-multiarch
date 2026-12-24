# Parity and error-checking codes

`make test-all` builds ecc.a and ecc.so for release and debug, checks
exports and runs all byte inputs. The routines have no library dependencies.
The linked sources document register clobbers and the historical conventions.

* [parity64](parity.s) takes a quadword in RDI and returns population
  modulo two in RAX. The original parity entry takes RAX instead.
* [checkparitybit and checkparity](checkparity.s) take a byte in DIL with
  parity at bit zero. checkparity63 takes a quadword in RDI with parity at
  bit 63 and also returns the predicted bit in EDX. For each, ESI selects
  even (0) or odd (1) and EAX reports a match (1) or mismatch (0).
* [hamming84](hamming.s) takes the low nibble of DIL, returning a byte in
  EAX with overall parity at bit zero. The other seven bits encode the
  data with checks at positions 1, 2 and 4 counting from the top.

The [examples](../../examples/ecc/) also exercise the historical register
entries and output formats.

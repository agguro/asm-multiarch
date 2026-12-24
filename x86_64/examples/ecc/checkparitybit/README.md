# Checking transmitted parity

Linux AMD64 PIE with GNU as and ld. Both algorithms in
[checkparity.s](../../../lib/ecc/checkparity.s) take the received value
in RDI and convention in ESI (0 even, 1 odd). They return EAX=1 for
consistent parity or 0 for a mismatch.

* `make` and `build/release/byte/checkparitybit` check 01101110 and
  01101111 under both conventions. The archive (updated 17 April 2021),
  GNU-as review, staging and tui/ecc examples put parity at bit zero.
  checkparitybit and its checkparity alias use the low byte. Shifting
  removes the parity bit. PUSHFQ captures PF, which is set for even
  population in the low result byte. Invert it, account for the variant,
  reconstruct the byte and compare.
* `make CONFIG=even` or `make CONFIG=odd` builds checkparity from
  tui/basics. checkparity63 saves bit 63 in AH using carry and checks
  the remaining data a byte at a time with PF and LOOPNZ. EDX returns
  the expected parity bit. The maintained version initializes AH and
  the full counter, fixes the inverted convention and omits the unused
  NUL placeholder. The sample has two set data bits and received bit 1.
  Even expects 0 and fails. Odd expects 1 and passes.

Matching parity cannot establish correctness. The two distinct bytes
01101111 and 00111111 both satisfy even parity. Two flipped bits can
go undetected. A mismatch establishes an error without locating it.

`make variants` checks all three configurations in release and DWARF,
including every byte in each lane, single-bit changes, the two-bit
counterexample, exact stdout and /dev/full. Failed writes exit 1.
Use `make CONFIG=even callgrind` to profile and `make clean` to clean up.

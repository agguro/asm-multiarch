# Unsigned 64-bit formatting

Linux AMD64 leaf functions, GNU as AT&T. No libc, allocation, global data
or alignment requirement. The custom register results below are for assembly
callers, not standard C return types. SysV nonvolatile registers and DF are
preserved. See each source header for volatile scratch registers.

| Symbol | RDI | RSI | RDX | Result |
|---|---|---|---|---|
| [u64toa](u64toa.s) | unsigned value | writable buffer | capacity | decimal, up to 20 bytes |
| [u64tohex](u64tohex.s) | unsigned value | writable buffer | capacity | 0x plus uppercase digits, up to 18 bytes |
| [u64tobin](u64tobin.s) | unsigned value | 65 writable bytes | mode | RAX = suffix pointer, RDX = suffix width |

Decimal and hex preserve RDI and fill backwards without a NUL. Use RSI
and RDX as pointer and count only on RAX = 0. On RAX = 1 the buffer is
short and may contain low digits. Capacity zero does not write. The decimal
reciprocal multiplication and hexadecimal nibble loop are retained.

Binary writes all 64 bits, most significant first, and a NUL. Mode 1..64
selects that many low bits. Mode 0 tracks the first one while emitting;
mode -1 uses LZCNT (check CPU support first). Both show zero as one digit.
Other modes now return NULL and width zero without touching memory rather
than forming a pointer outside the buffer. This is not a capacity argument.

## Provenance and checks

The three same-named subtree sources at 9ed3809f0 are the inputs. Staging
only added port comments; there were no separate archive selections in
the source map. Kept the write spans used by arguments, dirinfo, winsize,
print_uint8array and rotatebits. Bounds now precede pointer decrements.

Run make for a static archive and normal/debug shared objects. Use make
check for style, exports and ELF checks, make smoke for a short test, and
make test for both builds. The Python oracle uses a separate assembly probe
to inspect register results and DF. Native checks passed 57,228 calls per
build, including all widths, LZCNT, invalid modes, capacities 0..22,
unaligned buffers, canaries, power boundaries and seeded random values.
Auto is reported unavailable on CPUs lacking ABM/LZCNT. Use make disasm,
make size or make clean for inspection and cleanup.

## Packed BCD to ASCII

[bcd2ascii.s](bcd2ascii.s) provides all seven bcd2ascii_uintN functions.
Only valid BCD (each nibble 0..9) is supported. Preserve leading zeros;
no terminator is added. No runtime dependencies. See source for clobbers.

| N | Input | Result |
|---|---|---|
| 4, 8, 16, 32 | low N bits of RDI | N/4 ASCII bytes in RAX, units in AL |
| 64 | RDI | 16 bytes in RDX:RAX, units in AL |
| 128 | XMM0, AVX | RDI points to 32 writable bytes |
| 256 | YMM0, AVX2 | RDI points to 64 writable bytes |

The vector routines store two planes in input lane order: all high digits,
then all low digits. Thus packed bytes 12 34 (hex) give 13 at the start
of the first plane and 24 at the start of the second. Scalar results are
register values, not ready-to-print little-endian memory spans.

At 9ed3809f0 all seven width files defined the same seven symbols, differing
only in header filenames. Staging used the uint4 copy. One object now
provides all widths without duplicate definitions. Retained the rotate,
parallel mask/shift and SIMD strategies; corrected digit placement, full
64-bit expansion per eight digits, and the erroneous alphabetic adjustment
of nonzero decimal digits. The separate historical legacy APIs are not
aliases of this family.

The same make targets above include this module. Native normal and debug
tests each passed all 10,110 valid inputs through 16 bits and 1,027 cases
per larger width, with unaligned vector output and surrounding canaries.

## Packed BCD to binary

The six bcd2bin_uintN routines live in the matching .s files. They accept
only BCD digits 0..9, including leading zeros. There are no memory operands,
external dependencies or validation. See each source for scratch registers.

- N = 4, 8, 16, 32, 64: low N bits of RDI to RAX, baseline AMD64.
  Retains the mask and inline shift/add Horner algorithms. The 64-bit path
  now reduces both full eight-digit groups before scaling the first by 10^8.
- N = 128: RDI:RSI (high:low) to RDX:RAX (high:low), AVX2. The original
  comment reversed the return registers relative to the actual extraction.
  Staging repaired the mixed syntax but still returned 16 independent
  base-100 digits. The completed reduction combines them into a single
  unsigned integer with a full-width multiply and carry.

The smaller staged files differ from their 9ed3809f0 subtree inputs only
by port comments/formatting. The misleading bcd2bin_uint256.s instead
defines a binary-to-BCD routine and is tracked under that separate group.
No 256-bit decoder is claimed.

The normal and debug test runs each checked 22,569 valid inputs: exhaustive
through 16 bits, decimal boundaries, seeded random values and the carry
through bit 64. Use make test or make smoke as above.

## Variable-size binary to packed decimal

[bin2bcdP_big](bin2bcd_big.s) takes a count n in RDI (1..4294967295),
a little-endian unsigned source of n bytes in RSI and a disjoint destination
in RDX. Reserve **8 * ((155*n + 1023) >> 10)** bytes using 64-bit arithmetic.
This rounds up to whole 16-digit limbs: 4 input bytes need 8 output bytes,
32 need 40. The bound follows from 256^1024 < 10^(155*16). No alignment
or ISA extension needed. Output is little-endian packed BCD padded with
zeros, units in the low nibble; RAX mirrors the low limb. Invalid sizes
return zero without memory access; zero is also a valid low limb. The
caller must bound sizes and allocate both spans. Runtime is quadratic.

Staging only annotated the original incomplete double-dabble prototype.
A four-register chain could lose high digits and only its first word was
stored. The new chain uses the destination as workspace, applies add-three
before each shift, preserves nonvolatile registers and avoids word reads
past partial input limbs. The unpacked dword caller has a
separate stack slot because R11 does not survive a call.

Normal and debug make test each passed 1,812 checks including a guarded
source page, unaligned output canaries, random values, maxima, zero, invalid
counts and lengths up to 257 bytes. See source for clobbers.

## Fixed-width packed encoders

[bin2bcdP.s](bin2bcdP.s) exports bin2bcdP_uint4, bin2bcdP_uint8,
bin2bcdP_uint16, bin2bcdP_dword (32) and bin2bcdP_uint64. Supply the low
N bits of RDI. Read packed digits in RAX, or RDX:RAX for 64. Units occupy
bits 0..3, unused result bits are zero. No memory, ISA extensions, external
dependencies or error paths. Source contracts document scratch registers.

The nibble path adjusts values 10..15 by six. Byte and word converters
retain unrolled double dabble, the dword visits each adjustable digit
via rotates, and the quadword uses a parallel two-limb loop. Each now
adjusts all relevant digits before shifting. At 9ed3809f0 the P_uint128
and P_uint256 files were byte-identical copies of P_uint8, not wider
encoders. Staging repaired the dword labels but left missing digit positions.
For actual 16- or 32-byte integers use bin2bcdP_big.

Both make test builds passed every nibble, byte and word plus 4,128 dword
and 4,158 quadword inputs including maxima, powers of ten and random values.

## Unpacked encoders

[bin2bcdU.s](bin2bcdU.s) expands the packed encoders above, using one byte
per digit (0..9), units first, leading zeros retained, no terminator.
All calls follow AMD64 SysV stack alignment and may clobber volatile state.

| Public symbol | Inputs | Result | Dependency |
|---|---|---|---|
| bin2bcdU_uint4 | low nibble RDI | 2 bytes in RAX | bin2bcdP_uint4 |
| bin2bcdU_uint8, bin2bcd_uint8_unpacked | DIL | 3 bytes in RAX | bin2bcdP_uint8 |
| bin2bcdU_uint16 | DI | 5 bytes in RAX | bin2bcdP_uint16 |
| bin2bcdU_uint32 | RDI destination, RSI readable little-endian dword | 10 bytes at RDI and in RDX:RAX | bin2bcdP_big |
| bin2bcdU_uint64 | RDI value, RSI destination | 20 bytes at RSI | bin2bcdP_uint64 |

The original U_uint128 and U_uint256 files are identical byte converters;
their public name is retained as a tested alias. Staging corrected the
dword section and quadword dependency. The maintained wrappers also repair
16-bit instead of byte spacing, missing digits, unmasked stores and use of
a volatile destination across the nested call. The dword variant implements
both the documented register result and the original buffer interface.

Normal and debug make test passed all nibble, byte (both names) and word
inputs plus 4,101 cases each at 32 and 64 bits, including output canaries.

## Reciprocal and alternate digit extraction

[bin2bcd.s](bin2bcd.s) has no dependencies or ISA extensions. Inputs
occupy the low bits of RDI. Outputs are packed digits in RAX, units low,
unless noted. See source for volatile scratch registers.

- bin2bcd_uint4 handles the six non-BCD values of the low nibble.
- bin2bcd_uint8 and bin2bcd_uint16 use unrolled reciprocal extraction
  by tens and hundreds, respectively. bin2bcd_uint64 uses a reciprocal loop
  and an 80-bit shift register returning RDX:RAX.
- bin2bcd_uint4.packed retains its original eight-bit loop despite the
  name; bin2bcd_uint8.unpacked returns three digit bytes, units in AL;
  bin2bcd_uint8_packed is the unrolled double-dabble version.

[bin2bcd_lanes.s](bin2bcd_lanes.s) preserves the **units digit per unsigned
16-bit lane** operation. These routines are not full multiword converters;
use bin2bcdP_big for that. Each output word is its corresponding input
word modulo ten. Register-built constants require AVX2. The suffix _table
selects RIP-relative constants instead, requiring AVX for the 128-bit
version or AVX2 for the 256-bit version.

- bin2bcd_uint128 and bin2bcd_uint128_table: RDI:RSI to RDX:RAX.
- bin2bcd_uint256 and bin2bcd_uint256_table: YMM0 to 32 bytes at RDI,
  unaligned stores allowed, no terminator.

The original uint16 and uint32 source files duplicate the same symbol set
(no 32-bit function; use bin2bcdP_dword). The uint64 file repeats its
upper-width subset. Staging supplied missing constants, CFI and syntax
repairs but left the scalar hundreds and quadword logic incomplete.
The two register-based 256 files, including the misnamed bcd2bin source,
perform the same operation. The table variants now have distinct symbols
rather than colliding with those register versions. Source mapping reflects
these overlaps. Both make test builds passed exhaustive small scalar cases,
4,157 quadword cases, and all 65,536 word values per SIMD implementation.

## Fixed-width uppercase hexadecimal

These functions always include leading zeros and never write a prefix or
terminator. No external dependencies. Source contracts specify clobbers.
The standalone [byte routine](bin2hexascii_uint8.s) retains its original
Apache 2.0 notice. Other scalar routines are in [bin2hexascii.s](bin2hexascii.s).

| bin2hexascii_uintN | Input | Result |
|---|---|---|
| 4 | low nibble of DIL | ASCII in AL |
| 8 | DIL | first character in AH, second in AL |
| 16, 32 | DI, EDI | store EAX or RAX for four or eight characters |
| 64 | RDI | store RAX then RDX for sixteen characters |

[Vector versions](bin2hex_vectors.s) write to RDI, unaligned allowed.
An N-bit input requires N/4 writable bytes. Lane zero is processed first.
All use AVX2 except bin2hexascii_uint128_table, which needs AVX only.

- bin2hexascii_uint128 and bin2hexascii_uint256 take XMM0 and YMM0,
  respectively. High digits form the first plane and low digits the
  second. The _table alternatives use RIP-relative constants.
- bin2hex_uint128 takes RDX:RAX (AL first); bin2hex_uint256 takes YMM0.
  They interleave high and low digits for each byte. For example, input
  bytes AB CD start with ABCD instead of AC in the first plane.

The old uint4 bundle overlaps all standalone widths. Its table-based
versions compared against ASCII zero instead of nine. Staging corrected
mixed syntax and wide immediates but not truncated output or lane order.
The new scalar paths preserve setcc and parallel mask/shift strategies.
Interleaved SIMD now emits both halves of every lane. The test target
compares Python uppercase hex against exhaustive 4/8/16, 4,100 cases per
32/64 width and 1,024 unaligned canary cases per vector symbol. Both
normal and debug variants passed natively.

## Archive BCD to ASCII

The original nibblebcd2ascii, bytebcd2ascii, wordbcd2ascii, dwordbcd2ascii
and qwordbcd2ascii APIs are in [bcd2ascii.s](bcd2ascii.s). The low
4/8/16/32/64 bits of RDI are valid BCD. Register results match the
corresponding bcd2ascii_uintN functions. These names preserve scratch
registers too. The nibble code is identical, the byte and word keep the
distinct archive rotate sequences and wider paths reuse parallel expansion.
No dependencies beyond AMD64.

Both NASM directories contain identical sources. Review differs only in
source attribution; staging translates the same algorithms. The original
normal and DWARF ELF64 archive modes now produce format.a and format-dev.a
with only object members. The native oracle passed 12,164 cases per build,
including all valid inputs through a word. The same oracle passed against
the five original NASM objects linked privately in a temporary directory.

## Archive reverse double dabble

[bcd_reverse.s](bcd_reverse.s) exports nibblebcd2bin, bytebcd2bin,
wordbcd2bin, dwordbcd2bin and qwordbcd2bin. Pass valid packed decimal
in the low 4/8/16/32/64 bits of RDI. RAX receives the integer. All other
general registers are preserved; flags are volatile. No ISA extensions.

Both archive trees contain identical sources. Review and staging preserve
the same rotation, parallel subtraction and two-register carry strategies.
Original NASM checks exposed a real mismatch: the nibble prototype returned
2 for digit 5 and 6 for 9, and retained unrelated upper bits. Its internal
subtract-three demonstration is preserved as nibblebcd2bin_adjust
(input 0..12, subtract three if at least five). The decoder itself returns
the digit. Wider routines explicitly discard unrelated high bits and avoid
feeding an undefined incoming carry into the high end of the quadword.

Both native builds passed 18,374 valid inputs with noisy unused bits and
all 13 adjustment inputs. The original NASM versions were compared only
on selected boundaries after the original noisy-bit test failed.

## Archive branchless hexadecimal

[hex_legacy.s](hex_legacy.s) supplies nibblebin2hexascii, bytebin2hexascii,
wordbin2hexascii, dwordbin2hexascii and qwordbin2hexascii. Pass the low
4/8/16/32/64 bits of RDI. Read ASCII in RAX (RDX:RAX for a quadword),
with the rightmost digit in AL, not a byte span in display order. All
other general registers are preserved; flags are volatile. The last
routine requires SSE4.1 and also preserves XMM0..2. Others need baseline
AMD64 only.

Both archive directories contain identical sources, with equivalent review
and staging versions. Retained the carry adjustment, word rotation, parallel
scalar and packed SSE implementations. The quadword now saves its vectors
directly on the stack. Native normal and debug checks passed 74,008 cases
per build, including exhaustive 4/8/16-bit inputs. The same oracle passed
on the privately linked five original NASM objects.

## Archive rotating decimal encoders

[bcd_rotate.s](bcd_rotate.s) retains both .packed and .unpacked suffixes
for nibblebin2bcd, bytebin2bcd, wordbin2bcd, dwordbin2bcd and qwordbin2bcd.
Pass the low 4/8/16/32/64 bits of RDI. Read units in the low nibble
(packed) or byte (unpacked). No external dependencies. All non-result
registers are preserved; flags are volatile.

| Width | Packed | Unpacked |
|---|---|---|
| 4, 8, 16 | RAX | RAX |
| 32 | RAX | RDX:RAX |
| 64 | RDX:RAX | R8:RDX:RAX |

The example and snippet archives duplicate the same code. The misspelled
NASM declaration bibblebin2bcd.unpacked did not match a function label;
kept the documented nibble spelling as in review and staging. Retained
the rotate seed of three high bits and the double-dabble adjustment.
Corrected stale high RCX bits in LOOP, a byte mask that used the counter,
the overlap between pending source bits and dword digits, and uninitialized
high quadword output. Calls are now aligned. Running the historical loops
with arbitrary incoming RCX is unsafe; used decimal text instead.

Native normal and DWARF tests passed 74,292 cases per suffix per build
including every input through 16 bits and 32/64-bit boundaries. A separate
assembly probe poisons incoming RCX and RDX and captures all three outputs.

## Signed x87 packed decimal

[bcd_x87.s](bcd_x87.s) exports fpuhextobcd (signed 8-byte integer to
10-byte x87 BCD) and fpubcdtohex (inverse). RDI points to input, RSI to
output. No alignment required. Use only valid digits and magnitudes up to
999999999999999999; there is no validation. The first nine BCD bytes
hold pairs, units in the low nibble at offset zero. The last byte is 0x80
for negative, zero otherwise. The routines need one free x87 stack slot;
they balance the stack and leave the control word alone. See source for
status effects.

Despite historical references to hexadecimal, these operate on signed
binary integers, not ASCII. Both archive copies agree with review and
staging. Retained the original symbols despite their filenames. Native
normal, DWARF and separately assembled NASM reference tests passed 8,207
checks each, including both signs, limits, negative BCD zero, unaligned
addresses and canaries.

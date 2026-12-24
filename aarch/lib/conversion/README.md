# Unsigned conversion on Armv8-A

[u64toa](u64toa.s) follows the [x86_64 subtree and staging formatter](../../../x86_64/lib/conversion/u64toa.s).
The high product with the rounded-up reciprocal shifted right three bits
gives the quotient by ten. Subtracting ten times that quotient yields a digit.

Pass an unsigned value in x0, writable storage in x1 and its capacity in x2.
Success returns zero in x0, first digit in x1 and byte length in x2.
Digits are right-aligned without a NUL. Allow 20 bytes for all inputs.
Short buffers return one, leave x1 and x2 unchanged and retain only the
least significant digits that fit. Zero capacity writes nothing.
The AAPCS64 leaf may change x0 through x8 and flags.

Use [cross binutils and QEMU](../../README.md) with `make test-all` to build
conversion.a and conversion.so, inspect both modes and run the archive-linked
PIE probe. Release and DWARF each passed 13,179 guarded records including
powers of ten and neighbours, UINT64_MAX, deterministic random values
and every capacity from zero to 22. Use `make clean` for local cleanup.

[u64tohex](u64tohex.s) ports the [subtree and staging nibble loop](../../../x86_64/lib/conversion/u64tohex.s).
Use the same x0, x1 and x2 inputs and results as u64toa. The returned
length includes a lowercase 0x prefix followed by uppercase digits.
Allow 18 bytes. If the prefix cannot fit, no part of it is written.
The leaf may change x0–x6 and flags. Both archive-linked QEMU probes
passed 14,283 records including unaligned prefix stores, capacities
zero through 22 and powers of sixteen with neighbours.

[u64tobin](u64tobin.s) uses the [subtree and staging carry algorithm](../../../x86_64/lib/conversion/u64tobin.s).
Pass unsigned x0, 65 writable bytes at x1 and a mode in x2. The routine
writes all 64 bits most significant first followed by NUL, then returns
a suffix address in x0 and its length in x2. Modes 1 through 64 give
a fixed low-bit width. Zero tracks the first one while emitting digits.
Minus one uses baseline Armv8-A CLZ. Both automatic modes display one
digit for zero. Other modes return NULL and zero without stores.
May change x0, x2–x8 and flags. Both QEMU probes passed 44,590 guarded
records including every one-hot bit, width and invalid high mode bits.

## Fixed-width conversion probe

`make test-all` builds conversion.a and conversion.so in release and
DWARF modes. [The probe](conversion_probe.s) uses relative offsets in
[methods.inc](methods.inc) to call the archive entries. The [Python
oracle](fixed_test.py) checks returned words and guarded output buffers
at offsets 1 through 32 under QEMU. The register conventions below use
x1:x0 for a high:low pair. NEON selections require HWCAP_ASIMD.

## Packed BCD to ASCII

[bcd2ascii.s](bcd2ascii.s) follows [the x86_64 family](../../../x86_64/lib/conversion/README.md)
and the matching NASM copies in examples/conversion-routines and
snippets/Conversion-routines/Number-bases. Supply valid decimal nibbles.
Leading zeros remain and no terminator is added.

- bcd2ascii_uint4, uint8, uint16, uint32 and uint64 (same prefix) read
  low bits of x0. Each result has one ASCII byte per digit, units low
  in x0. The 64-bit input also returns the high eight digits in x1.
- nibblebcd2ascii, bytebcd2ascii, wordbcd2ascii, dwordbcd2ascii and
  qwordbcd2ascii preserve other integer registers. The byte and word
  versions interleave ASCII prefixes by narrow rotations. The wider
  versions share parallel mask expansion with the modern entries.
- bcd2ascii_uint128 takes q0 and bcd2ascii_uint256 takes q0 followed by
  q1. Supply 32 or 64 writable bytes at x0. All high digits in lane
  order precede all low digits. Input bytes 0x12, 0x34 start the planes
  with “13” and “24” respectively.

Both builds passed all 10,110 valid inputs through 16 bits per family,
including noisy unused bits, plus 1,027 cases per wider symbol.

## Packed BCD to binary

The bcd2bin_uintN entries take valid decimal nibbles, units low, and
return an unsigned integer. The scalar 4, 8, 16, 32 and 64-bit inputs
use the low N bits of x0 and return x0. The nibble uses masking.
The byte scales tens by shifts and adds. The larger widths rotate
digits into an unrolled Horner reduction. At 64 bits, two eight-digit
groups combine with a factor of 10^8.

[bcd2bin_uint128](bcd2bin_uint128.s) takes and returns x1:x0.
It uses ASIMD to turn 16 digit pairs into base-100 bytes. Two parallel
accumulators produce the high and low decimal groups. The scalar
alternative bcd2bin_uint128_scalar uses two calls to bcd2bin_uint64.
Both combine the groups with a full-width product by 10^16 and carry.
The historical 256-bit filename belongs to the reverse conversion.

The [x86_64 decoder family](../../../x86_64/lib/conversion/README.md)
supplied the algorithms. Both target builds passed 22,569 comparisons
plus 4,195 scalar alternate calls, including decimal boundaries, noisy
unused bits and values around 2^64.

## Archive reverse double dabble

[bcd_reverse.s](bcd_reverse.s) preserves the NASM nibblebcd2bin,
bytebcd2bin, wordbcd2bin, dwordbcd2bin and qwordbcd2bin APIs for
valid packed digits in the low 4, 8, 16, 32 or 64 bits of x0.
Return the integer in x0, preserving other integer registers.
The examples/conversion-routines and snippets/Conversion-routines/Number-bases
copies agree. See the [x86_64 correction history](../../../x86_64/lib/conversion/README.md).

The original nibble adjustment alone changed valid digits 5–9.
The decoder masks the digit. nibblebcd2bin_adjust separately subtracts
three from shifted values 5–12 and leaves 0–4 alone. Byte and word
loops rotate recovered bits into the high end of a word. Dword uses
a high-half mask and qword transfers bits across two registers with
EXTR. Both builds passed 18,374 valid cases plus all 13 adjustment inputs.

## Variable-size packed conversion

[bin2bcdP_big](bin2bcd_big.s) ports the [multiword double dabble](../../../x86_64/lib/conversion/bin2bcd_big.s).
Pass a byte count in x0, a little-endian source in x1 and disjoint
writable storage in x2. Allocate `8 * ceil(155 * count / 1024)` bytes.
Each limb holds 16 packed decimal digits, units first in the low nibble
of the first byte. All limbs are overwritten. Return the lowest limb
in x0. Counts outside 1 through 2^32−1 return zero without memory access.
No alignment is required in normal memory. Work grows quadratically.

The test places the source against an inaccessible page, checks it
after conversion and compares every destination byte and both guards.
Both builds passed 1,812 checks including three invalid counts and
inputs up to 257 bytes.

## Fixed-width packed conversion

[bin2bcdP.s](bin2bcdP.s) follows the [x86 implementations](../../../x86_64/lib/conversion/bin2bcdP.s).
Supply the unsigned value in the low bits of x0. The return value
has units in the low nibble and zero padding above the highest digit.

| Entry | Bits | Result | Method |
|---|---:|---|---|
| bin2bcdP_uint4 | 4 | x0 | Conditional addition of six |
| bin2bcdP_uint8 | 8 | x0 | Unrolled digit corrections |
| bin2bcdP_uint16 | 16 | x0 | Unrolled digit corrections |
| bin2bcdP_dword | 32 | x0 | Unrolled nine-digit rotation |
| bin2bcdP_uint64 | 64 | x1:x0 | Parallel two-limb corrections |

Both builds passed all inputs through 16 bits and 4,126 dword and
4,156 quadword inputs including decimal boundaries. The historical
128 and 256 filenames mapped to the byte group supply no wider API.

## Unpacked conversion

[bin2bcdU.s](bin2bcdU.s) expands the packed routines above to one
numeric digit per byte, units first, without a terminator. The
[x86 calling conventions](../../../x86_64/lib/conversion/bin2bcdU.s)
include two distinct buffer interfaces.

* bin2bcdU_uint4, bin2bcdU_uint8 (alias bin2bcd_uint8_unpacked) and
  bin2bcdU_uint16 take the low bits of x0 and return two, three or
  five digit bytes in x0 with remaining bits zero.
* bin2bcdU_uint32 takes a ten-byte destination in x0 and the address
  of four little-endian bytes in x1. It calls bin2bcdP_big and also
  returns the ten output bytes in x1:x0.
* bin2bcdU_uint64 takes an integer in x0 and writes twenty bytes at x1.

Both builds passed 74,346 calls including the alias, guarded writes
at 32 different offsets and comparisons of both uint32 results.

## Reciprocal and alternate digit extraction

[bin2bcd.s](bin2bcd.s) preserves the [scalar methods](../../../x86_64/lib/conversion/bin2bcd.s).
The unsigned argument occupies the low bits of x0. Packed digits
start with units in the low nibble. Results use x0 except for
bin2bcd_uint64, which uses x1:x0.

* bin2bcd_uint4 tests the carry into the tens nibble after adding six.
* bin2bcd_uint8 and bin2bcd_uint16 extract digits or pairs by reciprocal
  multiplication. bin2bcd_uint64 feeds twenty remainders into 80 bits.
* bin2bcd_uint4.packed consumes a **byte** in eight loop iterations.
  bin2bcd_uint8.unpacked uses the same loop and expands to digit bytes.
  bin2bcd_uint8_packed unrolls the full byte operation.

[bin2bcd_lanes.s](bin2bcd_lanes.s) implements the [independent word
operations](../../../x86_64/lib/conversion/bin2bcd_lanes.s). Check
HWCAP_ASIMD first. Each unsigned halfword becomes its remainder modulo
ten in place within the result. bin2bcd_uint128 takes and returns eight
lanes in x1:x0. bin2bcd_uint256 takes sixteen lanes in v0 then v1
and writes 32 bytes at x0, allowing unaligned normal memory.
bin2bcd_uint128_table and bin2bcd_uint256_table load constants from
read-only storage. The other versions broadcast immediate values.

Both builds covered all scalar inputs through 16 bits, 4,156 quadwords
and the entire halfword domain distributed across each vector routine.

## Archive forward rotations

[bcd_rotate.s](bcd_rotate.s) ports [the corrected rotate paths](../../../x86_64/lib/conversion/bcd_rotate.s).
The two NASM collections under examples/conversion-routines and
snippets/Conversion-routines/Number-bases have identical copies.
Each name below has .packed and .unpacked suffixes. Supply the low
bits of x0. Units come first in the low nibble or low byte.

| Base | Bits | Packed | Unpacked |
|---|---:|---|---|
| nibblebin2bcd | 4 | x0 | x0 |
| bytebin2bcd | 8 | x0 | x0 |
| wordbin2bcd | 16 | x0 | x0 |
| dwordbin2bcd | 32 | x0 | x1:x0 |
| qwordbin2bcd | 64 | x1:x0 | 20 bytes via x8 |

Three leading bits seed a valid digit. Narrow paths rotate the
remaining bits into the same register. Dword and qword use separate
pending bits and a carry chain. Integer scratch registers are saved.
The largest unpacked result uses AAPCS64 indirect aggregate return.
Each build passed 74,090 calls per format with guards around that buffer.

## Signed x87 decimal interchange

[bcd_x87.s](bcd_x87.s) preserves the ten-byte memory format and
the two archive names from examples/conversion-routines and
snippets/Conversion-routines/Number-bases. Arm lacks the [x87
instructions](../../../x86_64/lib/conversion/bcd_x87.s), register
stack and status word. Integer arithmetic preserves valid conversion
results without emulating that processor state or invalid inputs.

Both entries take source x0 and destination x1 with no alignment
requirement in normal memory. Use magnitudes below 10^18 and valid
packed decimal digits. The first nine bytes store digit pairs with
units in the first low nibble. Byte nine is 0x80 for negative values
or zero for positive values.

* fpubcdtohex reduces eighteen digits and writes eight signed
  little-endian bytes. Both decimal zeros decode to zero.
* fpuhextobcd reads eight signed little-endian bytes, calls
  bin2bcd_uint64 on the magnitude and writes ten bytes.

Both builds passed all 8,207 x86 test vectors, including unaligned
inputs, guarded destinations, signed extremes and negative zero.

## Archive hexadecimal

[hex_legacy.s](hex_legacy.s) follows [the archive correction method](../../../x86_64/lib/conversion/hex_legacy.s).
The examples and snippets copies match. Each digit from A to F gets
a prefix of four and a low nibble reduced by nine. Narrow entries
adjust digits individually and larger entries adjust bytes in parallel.

nibblebin2hexascii, bytebin2hexascii, wordbin2hexascii and
dwordbin2hexascii take the low 4, 8, 16 or 32 bits of x0 and return
uppercase digits in x0 with units low. qwordbin2hexascii returns
sixteen digits in x1:x0 and saves vector scratch registers.
Check HWCAP_ASIMD for this and both chaos demo variants. The
_volatile suffix permits v0–v2 clobbers and _display also reverses
the result for direct stores of x0 then x1. The _scalar suffix
selects a baseline implementation with units low.

Both builds passed all inputs through word size, 4,126 dwords and
4,156 qwords for each of the four qword methods.

## Uppercase hexadecimal fields

[Scalar code](bin2hexascii.s) and the [Apache-licensed byte routine](bin2hexascii_uint8.s)
use the low bits of x0 and skip seven punctuation characters for A–F.
As in the [x86 API](../../../x86_64/lib/conversion/README.md),
bin2hexascii_uint4, bin2hexascii_uint16 and bin2hexascii_uint32
return one, four or eight characters in x0, first character low.
bin2hexascii_uint64 returns sixteen characters for stores of x0 then
x1. The exception is bin2hexascii_uint8 with its first digit in bits
8–15 and second in bits 0–7.

[Vector entries](bin2hex_vectors.s) require HWCAP_ASIMD. Pass the
destination in x0 and 16 bytes in v0 or 32 bytes in v0 followed by v1.
Allow 32 or 64 output bytes without a terminator. All operate in lane
order. bin2hexascii_uint128 and bin2hexascii_uint256 store all high
digits then all low digits. Their _table counterparts load aligned
constants. bin2hex_uint128 and bin2hex_uint256 interleave the two
digits per byte with ST2. Both interleaved entries use vector inputs
on Arm, including the former x86 register-pair path.

Each build passed 74,090 scalar cases and 1,280 guarded vectors per
entry including every byte value at every lane position.

The [chaos demo](../../examples/random/chaos_demo/README.md) assembles
a separate chaos_display object with display-order qwordbin2hexascii.
Its optional chaos_volatile definition permits vector scratch changes.

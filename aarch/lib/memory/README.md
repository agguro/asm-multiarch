# Aligned memory operations

These Linux AAPCS64 ports follow Agner Fog’s [MASM examples](../../../nasm-archive/manuals/Agner-Fog/asmexamples/)
and the [i386 copy variants](../../../x86_64/non-pie/legacy/memcpy/README.md).
Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html.
PC-relative addresses allow PIE. Select by symbol in memory.a or memory.so.
Use normal memory and ensure each range is valid. All routines return
the original destination x0 and have no error indication.

## Copy

Pass destination x0, disjoint source x1 and byte count x2. See
[memcpy.s](memcpy.s) for clobbers. _memcpy uses scalar chunks down to
single bytes. For users with HWCAP_ASIMD the following entries peel
to an aligned destination for lengths at least 64 and store 32-byte
pairs. They may read the entire aligned blocks containing the source.

* memcpy_ext dispatches on the source offset to immediate EXT pairs.
  PALIGNR and its VEX three-operand alternative both map to this
  non-destructive operation.
* memcpy_merge combines two zero-filled byte permutations with OR,
  preserving the SSE2 shift-and-merge idea. The x86 special shuffles
  at offsets 4, 8 and 12 use the same byte indices here.
* memcpy_tbl uses two-register table lookup for the shuffle appendix.

Select scalar or an available vector entry in the caller, replacing
CPUID dispatch. The protected 64-bit aliases _CacheBypassLimit and
_NonTempMoveLimit start at 4 MiB. Set before concurrent use. Larger
bulk copies use STNP, an Arm locality hint without guaranteed bypass.
No special ordering or cross-thread synchronization is provided.

## Verification

With the [cross tools](../../README.md), run `make test-all` or
`make clean`. The archive-linked PIE runs with
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/probe`.
The shared library is inspected separately. Success is silent, 77
indicates missing ASIMD, 2 a protection error and 1 a mismatch.
Both release and debug passed 197,632 calls per copy symbol under QEMU
user. The harness covers lengths 0 through 192, every alignment pair,
either span against protected memory and thresholds zero and 4 MiB.
It checks all 512 bytes, the returned destination in x0 and stack balance.

## Overlap-safe move

[memmove.s](memmove.s) follows [the reverse kernels](../../../x86_64/non-pie/legacy/memmove/README.md).
Use _memmove, memmove_ext, memmove_merge or memmove_tbl with the
corresponding copy contract extended to overlapping spans. Equal
pointers return immediately. An unsigned distance below the length
selects a descending loop that aligns the high edge and retains
the next high vector before storing. Other moves tail-call the
matching forward copy. The same cache threshold applies.

Each move symbol passed 296,448 guarded comparisons per build under
QEMU user, including both directions, distances 0–15 and 49–79,
and lengths 0–192. The reference always reads an immutable snapshot.

## Byte fill

[memset.s](memset.s) ports [the two SSE2 policies](../../../x86_64/non-pie/legacy/memset/README.md).
Pass destination x0, integer w1 and count x2. Only the low byte is
stored. _memset uses multiplication to replicate that byte and a
fall-through sequence for the last 0–16 bytes. With HWCAP_ASIMD,
memset_neon retains the original ordinary stores above the threshold.
memset_stream uses STNP pairs in the aligned interior above that limit.
Both use overlapping edge vectors for counts greater than 16.

All three passed 98,816 calls each per release and debug QEMU run
across the same lengths, 16 destination offsets, 16 values with
upper bits set and both cache settings.

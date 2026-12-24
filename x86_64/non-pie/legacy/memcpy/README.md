# Agner Fog's i386 copy routines

Agner Fog, created 2008-07-09 and revised 2008-08-24. Copyright (c)
2008 GNU General Public License www.gnu.org/copyleft/gpl.html.
The historical MASM example and GNU review use absolute dispatch tables,
so this is an ELF32 fixed-layout exception. The original source is credited
to www.agner.org/optimize/asmexamples.zip.

`_memcpy(destination, source, count)` uses i386 cdecl with three
32-bit arguments. It returns the original destination in EAX. EAX, ECX,
EDX, XMM0 through XMM5 and flags may change. Ranges must be disjoint.
The aligned merges can read unused bytes from the same mapped pages as
the source. Do not use this with device memory. The internal
`__memcpyEntry2` requires ESI and EDI already saved and populated.

Under 64 bytes, the code copies 32/16/8/4/2/1-byte pieces. Larger copies
peel bytes to align the destination, merge adjacent aligned source
vectors in pairs of 16 bytes, then handle the tail. The shared block
macros advance pointers instead of indexing negatively from the end.
The default 4 MiB _CacheBypassLimit also has the name _NonTempMoveLimit
used by memmove. Above that limit, aligned MOVNTPS and misaligned
MOVNTDQ paths end with SFENCE. The limit applies to the 32-byte bulk.

| ISA | Cached misaligned path |
|---|---|
| auto | Install the SSE2 or SSSE3 table using CPUID leaf 1 ECX bit 9 |
| sse2 | Shift and OR, with lane shuffles for offsets 4, 8 and 12 |
| ssse3 | PALIGNR per offset |
| shuffle | Archive appendix's PSHUFB masks with a common loop |
| avx | Archive appendix's three-register VPALIGNR idea using XMM registers |

The MASM text after END also sketches a prospective SSE5 PPERM with
a 0..31 permutation mask, and discusses splitting YMM lanes. Neither
was an assembled target. Those speculative sketches remain in the
archive. The PSHUFB and VEX alternatives above are executable here.

`make variants` runs release and DWARF tests under qemu-i386 -cpu max.
`make ISA=auto RUNNER='qemu-i386 -cpu max,-ssse3' test` exercises the
fallback. Use `make RUNNER= test` only on a host permitting i386 Linux
system calls. Native execution here stopped with Bad system call.
Each run checks 99,588 calls across lengths 0..192, every source and
destination alignment, both cache policies and guard-page boundaries.
It compares the entire page with a snapshot reference and checks EAX,
saved registers, ESP and the direction flag. No timings are inferred.

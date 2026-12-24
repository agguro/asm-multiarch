# Overlap-safe i386 move

Agner Fog, created and last modified 2008-07-09. Copyright (c) 2008
GNU General Public License www.gnu.org/copyleft/gpl.html. Original
MASM source from www.agner.org/optimize/asmexamples.zip.

`_memmove(destination, source, count)` takes three i386 cdecl arguments
and returns destination in EAX. EAX, ECX, EDX, XMM0 through XMM3 and
flags may change. The archive and review rely on the internal forward
entry from [memcpy](../memcpy/README.md) and a differently named cache
threshold. Both threshold symbols now share the same 4 MiB object.
Absolute alignment tables require a fixed-address ELF32 link.

An unsigned destination minus source below count selects the reverse
path. It aligns the high edge, carries the next high vector between
iterations and loads before overwriting overlapping data. The shared
kernels retain the 32/16/8/4/2/1 small copies, three special shuffle
offsets and non-temporal stores. See memcpy for the mapped-page assumption.

`make variants` tests auto, sse2 and ssse3 in release and DWARF builds
under qemu-i386. Each run performs 198,404 full-page comparisons against
a snapshot, checking both directions, aliasing, lengths 0..192, all
alignment pairs, cache and bypass stores, ABI and guard pages.
Native i386 execution is unavailable in this session.

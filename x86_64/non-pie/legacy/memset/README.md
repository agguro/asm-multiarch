# i386 SSE2 byte fill

Agner Fog, created and last modified 2008-07-16. Copyright (c) 2008
GNU General Public License www.gnu.org/copyleft/gpl.html. Original
MASM source from www.agner.org/optimize/asmexamples.zip.

`_memset(destination, value, count)` takes three i386 cdecl arguments,
uses the low byte of value and returns destination in EAX. EAX, ECX,
EDX, XMM0 and flags may change. The 17-entry absolute jump table and
[shared cache limit](../memcpy/README.md) require a fixed ELF32 link.

Lengths through 16 use fall-through scalar stores. Above 16, broadcast
with IMUL and PSHUFD, cover both edges with overlapping quadword stores
and fill the aligned interior. The archive and review describe cache
bypass, but both actually use MOVDQU above the threshold. ISA=auto
keeps those instructions. ISA=streaming selects MOVNTDQ and SFENCE.

`make variants` runs both paths under qemu-i386 in release and DWARF,
forcing each side of the threshold. Each run compares 99,588 whole
pages against REP STOSB including 0..192 bytes, all 16 alignments,
16 repeated-byte values, a high-bit truncation case at the guard edge,
saved registers, return pointer and direction flag. Native i386 execution
is unavailable here.

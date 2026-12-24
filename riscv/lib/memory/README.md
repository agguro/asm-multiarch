# Aligned memory operations

Agner Fog's [MASM examples](../../../nasm-archive/manuals/Agner-Fog/asmexamples/)
date from July 2008 with copy revisions in August. Copyright (c) 2008
GNU General Public License www.gnu.org/copyleft/gpl.html. The Linux
RV64GC LP64D ports use PC-relative addressing for PIE. Link memory.a
or memory.so. Use normal memory with valid ranges. Each routine returns
its original destination a0 and has no error return. Allow changes to
volatile registers. Vector variants require Linux HWCAP V and V 1.0,
and also change vl and vtype. Select an entry after checking capabilities.

## Copy and move

[Copy](memcpy.s) takes destination a0, disjoint source a1 and byte
count a2. [Move](memmove.s) also accepts overlap. An unsigned distance
below the count selects descending traversal for higher destinations.
The routines fetch an entire chunk before storing it. Identical move
pointers return immediately.

| Copy | Move | Method |
| --- | --- | --- |
| _memcpy | _memmove | Naturally aligned scalar chunks of 8, 4, 2 and 1 bytes |
| memcpy_slide | memmove_slide | Slide the aligned source window down by its byte offset |
| memcpy_gather | memmove_gather | Gather using incrementing byte indices plus the offset |
| memcpy_merge | memmove_merge | Shift zero-padded fragments in opposite directions and OR |

At 64 bytes the vector paths peel to a 16-byte destination boundary.
Each bulk iteration processes 32 bytes. Misaligned sources require the
three containing 16-byte blocks to be readable. LMUL four provides room
for all three at VLEN 128. See the [x86 copy](../../../x86_64/non-pie/legacy/memcpy/README.md)
and [reverse paths](../../../x86_64/non-pie/legacy/memmove/README.md).
PALIGNR and VPALIGNR map to the same non-destructive slide. Indexed
gather covers the shuffle appendix. The shift-and-OR path uses general
byte offsets including the original special cases 4, 8 and 12.

## Fill and locality

[Fill](memset.s) accepts destination a0, low byte of a1 and count a2.
_memset broadcasts by multiplication and handles up to 16 remaining
bytes by entering a fixed-width store sequence. memset_vector and
memset_stream use overlapping edge vectors and an aligned interior.
The former retains ordinary stores as in the [original](../../../x86_64/non-pie/legacy/memset/README.md).

_CacheBypassLimit and _NonTempMoveLimit name the same 64-bit object,
initially 4 MiB. Configure before concurrent use. Vector copy and move
compare the bulk length to this threshold. memset_stream uses the full
length. Above it the bulk stores have NTL.ALL hints and a trailing
write fence. The hint encoding is a no-op on cores without Zihintntl.
No cache behavior or performance is guaranteed.

## Verification

Run `make -j4 test-all` to inspect the shared exports and run the
[archive probe](probe.s) in release and DWARF under qemu-riscv64.
Both modes passed scalar checks with V disabled, status 77 for an
unsupported vector request and vector checks at VLEN 128 and 256.
Each tested copy entry made 197,632 calls per run, each move 296,448
and each fill 98,816. The probe checks lengths 0–192, all 16 offsets
per operand or 16 fill values, limits zero and 4 MiB, the returned
pointer, stack balance and all 512 bytes against a snapshot. A protected
region follows the window. Exit 1 indicates a mismatch and 2 a protection
failure. QEMU verifies results without establishing physical cache effects.

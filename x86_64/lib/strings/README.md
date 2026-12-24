# Linux AMD64 strings

## Byte string length

Run `make` to build build/length.a and build/length.so with GNU binutils.
Link either object individually or select by symbol from the archive:
`strlen` (aligned 8-byte integer) or `strlen_sse2` (aligned 16-byte SSE2).
Both are baseline AMD64 PIC, no CRT or external dependencies. The length targets
cover both length routines; case conversion is described below.

Pass a NUL-terminated string in RDI. RAX returns its byte count excluding
the NUL. See [strlen.s](strlen.s) and [strlen_sse2.s](strlen_sse2.s) for
clobbers. Full aligned blocks must be readable, including bytes after NUL;
SSE2 can read bytes before the pointer in the same block. Neither routine
crosses the page containing the terminator. Not suitable for MMIO.

The original subtree's strlen.s and staging lib/strings/strlen agree apart
from comments and whitespace. They peel bytes to alignment and locate the
first zero via subtraction and BSF. The SSE2 function preserves Agner Fog's
2008-07-06 Linux AMD64 alternative inside the final comment of
nasm-archive/manuals/Agner-Fog/asmexamples/strlenSSE2.asm (GNU GPL notice
in source). It masks the initial prefix from a packed comparison. The review
checkpoint contains only the 32-bit procedure. The Windows calling convention
is not a Linux variant. Keep the two implementations and their notices separate.

Run `make check` for static inspection, `make test` or `make smoke` for the
bounded [PIE harness](../../tests/strings/length_test.s), `make disasm size`
for inspection and `make clean` for cleanup. Native exit 0 observed for
258 lengths × 16 terminator positions per routine, including empty strings,
preceding zeros, high-bit bytes and a protected next page. A nonzero result
or signal is failure. Shared exports were inspected, runtime tests link the
static archive. The harness requires Linux mprotect and a 4 KiB page size.

## In-place ASCII case family

From this directory use GNU binutils and make. The parent include tree is
required for vector builds; use `as --64 -I ../../include`. No CRT. Build
with `make` for build/case.a, build/case-dev.a (DWARF) and build/case.so.
Each archive member is independently linkable. Use the symbol suffix to
select the implementation explicitly; there is no CPU dispatch in the API.

| Entry points | Algorithm | Return and minimum ISA |
|---|---|---|
| toupper, tolower, switchcase | Historical LODSB/STOSB with branches | Preserve RAX, RSI, RDI; AMD64 |
| toupper_gpr, tolower_gpr, switchcase_gpr | Scalar SETcc masks | Original pointer in RAX; AMD64 |
| switchcase_branch | Scalar unsigned range branches | Original pointer; AMD64 |
| toupper_xmm, tolower_xmm, switchcase_xmm | 16-byte packed masks | Original pointer; SSE2 |
| toupper_ymm, tolower_ymm, switchcase_ymm | 32-byte packed masks | Original pointer; AVX2 |
| toupper_zmm, tolower_zmm, switchcase_zmm | 64-byte predicate masks | Original pointer; AVX-512F + BW |

RDI points to a writable NUL-terminated byte string. Transform only ASCII
letters; bytes with bit 7 set are not letters. No locale conversion, error
return or allocation. Not libc's single-character APIs: avoid symbol clashes.
Callers must allow volatile registers and flags to change (see each header),
including upper vector state cleared by VZEROUPPER for YMM/ZMM. Readable
aligned blocks are required through the terminator. Vector paths peel to
alignment and check for zero **before** storing; a final partial block uses
the byte loop. See [the common body](../../include/macros/ascii_case.inc).

The two archive copies (examples/conversion-routines and
snippets/Conversion-routines/Strings) are identical per procedure. The
review and staging legacy ports retained the incorrect lowercase range
test; this version tests uppercase input. The original switchcase entry
was misspelled. The subtree XMM switch source was really a branch loop;
it survives as switchcase_branch alongside actual SIMD. The corrected
masks use strict comparisons at both exclusive bounds and do not destroy
range constants on a second iteration. The ZMM code now uses 64 mask
bits and a real termination test. The archive's normal and DWARF build
choices survive, without placing raw source files in static archives.

`make case-check` performs static inspections. `make case-test CASE=ymm`
runs one family; select legacy, branch, gpr, xmm, ymm, zmm or all. The
Python 3 harness checks Linux CPU flags and refuses an explicitly unsupported
family. Native normal and debug tests passed for legacy, branch, GPR, SSE2
and AVX2: 8,645 cases per symbol covering all byte values, offsets and
short tails, NUL preservation, canaries, a protected next page and ABI
checks. AVX-512F/BW passed the same checks under Intel SDE SKX in both builds.
Use `make case-test-sde SDE=/opt/sde/sde64` for emulation or
`make case-test CASE=zmm` on a supporting host. `make test` includes length
and case; `make smoke` uses length and GPR. Use `make clean` for cleanup.

## Carry-based palindrome predicates

[palindrome.s](palindrome.s) exports palindrome_check (RDI string, calls
strlen) and Palindrome.check (RSI string, inline LODSB). Both require a
readable NUL-terminated byte string. CF is clear for equality and set for
mismatch; inspect immediately. See source for clobbers and the
[palindrome demo](../../examples/tui/palindrome/README.md) for functional
tests. Make palindrome-check inspects the dedicated archive and shared build.

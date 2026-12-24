# Byte string length

Pass a NUL-terminated pointer in a0 and receive the byte count in a0.
Use ordinary memory with readable aligned blocks containing the endpoints.
No writes or error indication. See individual source headers for clobbers.
Select by symbol from length.a or length.so.

* [strlen](strlen.s) follows [the Linux scalar routine](../../../x86_64/lib/strings/README.md).
  Peel to eight-byte alignment and detect zero bytes by subtraction.
  The low mask byte is examined first so borrow cannot introduce an
  earlier false match. No optional bit-counting extension is required.
* [strlen32 and _strlen](strlen32.s) follow the [legacy pair](../../../x86_64/non-pie/legacy/strlen/README.md).
  Mask the prefix of the first four-byte word to ones.
* [strlen_vector](strlen_vector.s) preserves both aligned SSE2 searches
  in Agner Fog’s [archive](../../../nasm-archive/manuals/Agner-Fog/asmexamples/).
  Require Linux HWCAP V and RVV 1.0. Compare exactly 16 bytes, discard
  earlier matches with a lane mask and find the first set bit. Only
  this function enables V with a scoped assembler option.

With the [cross tools](../../README.md), `make test-all` builds and
inspects both libraries and runs the archive-linked PIE in release and
debug. QEMU user passed 4,128 cases per routine per applicable run
across lengths 0–257, all terminator positions, false prefix matches,
high bytes and a protected next region. The scalar runs disabled V.
An explicit vector request without V returned 77. Vector runs used
VLEN 128 and 256. Run the scalar test after make with
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/length_test`.
Success exits silently with status zero.

## In-place ASCII case

The [x86_64 case family](../../../x86_64/lib/strings/README.md)
and identical NASM pairs in examples/conversion-routines and
snippets/Conversion-routines/Strings supply these routines. Pass
writable NUL-terminated bytes in a0. Each returns the original a0,
transforms only ASCII letters and leaves the terminator and suffix
alone. No locale, allocation or error return. Avoid linking the
historical names in place of libc single-character functions.

| Symbol selection | Implementation |
|---|---|
| toupper, tolower, switchcase | Preserve integer registers and advance separate load and store cursors |
| Add _gpr | Scalar unsigned comparisons and Boolean masks |
| switchcase_branch | Two unsigned range branches from the earlier XMM example |
| Add _xmm | 16 bytes with LMUL 1 |
| Add _ymm | 32 bytes with LMUL 2 |
| Add _zmm | 64 bytes with LMUL 4 |

The suffixes identify historical widths. All packed paths require
Linux HWCAP V (bit 21) and V 1.0. Callers must check it before selecting them. The
[shared implementation](../../include/macros/ascii_case.inc) peels bytes
to alignment and checks for any zero lane with vfirst.m before
storing. A block containing zero is processed bytewise. Allow readable
aligned blocks through the terminator. High-bit bytes pass unchanged.
The corrected lowercase operation tests uppercase input.

Use `make case-check` for case.a, case.so and probe inspection and
`make case-test CASE=ymm` to select one family. Choices are legacy,
branch, gpr, xmm, ymm, zmm and all. `make test-all` checks both builds.
QEMU replaces the x86-only SDE selection. The archive-linked harness
passed 8,645 cases per symbol per build, including all byte values,
64 start offsets, a protected following region, before and after guards,
pointer results, sp and s0–s11 checks and legacy a1–a3 preservation.
Vector cases run at VLEN 128 and 256 and return 77 with V disabled.

[palindrome.s](palindrome.s) includes two direct-call byte predicates
in length.a and length.so. The private result in t6 replaces x86 carry.
Zero means a palindrome and one means a mismatch. Branch on t6 immediately.
palindrome_check takes a terminated string in a0, uses strlen and preserves
a0 and a1. Allow other volatile registers to change. Palindrome.check
uses a1, scans inline and preserves its argument and scratch registers.
[The example](../../examples/tui/palindrome/README.md) tests both in QEMU.

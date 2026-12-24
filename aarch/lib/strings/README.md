# Byte string length

All three AAPCS64 leaves take a NUL-terminated string in x0 and return the
number of bytes before the terminator in x0. Use ordinary readable memory
through the final aligned block. None writes memory.

* [strlen](strlen.s) uses Armv8-A integer instructions and clobbers x1–x4
  and NZCV. It scans to eight-byte alignment and finds the first zero by
  subtraction and a high-bit mask, following [the scalar source](../../../x86_64/lib/strings/strlen.s).
* [strlen32](strlen32.s), also exported as _strlen, aligns down and
  masks preceding bytes to ones before the four-byte subtraction test.
  Allow reads of the full first word. Clobbers x1–x5 and NZCV. This ports
  Agner Fog’s [strlen32.asm](../../../nasm-archive/manuals/Agner-Fog/asmexamples/strlen32.asm).
  Select by symbol. The [i386 pair](../../../x86_64/non-pie/legacy/strlen/README.md)
  needs no fixed addresses on Arm. Its SSE2 algorithm shares strlen_neon.
* [strlen_neon](strlen_neon.s) needs Linux HWCAP_ASIMD and clobbers x1–x3,
  v0 and NZCV. The first 16-byte aligned block may include preceding bytes.
  SHRN packs two comparisons per byte and shifts discard prefix matches.
  This adapts Agner Fog's [64-bit alternative](../../../nasm-archive/manuals/Agner-Fog/asmexamples/strlenSSE2.asm)
  and [the Linux port](../../../x86_64/lib/strings/strlen_sse2.s).
  The source retains its original GPL notice.

With the [cross tools](../../README.md), run `make` for the static archive,
shared object and test PIE under build/release/default. Use `make debug`,
`make check`, `make test-all` or `make clean`. Run the test manually with
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/length_test`.
It checks ASIMD in auxv and returns 77 if unavailable. Both modes exited
silently with status zero under QEMU user. Each routine passed 4,128
cases against a protected region, covering all 16 terminator positions
and lengths from 0 to 257. Runtime tests link the static archive.

## Carry-based palindrome predicates

[palindrome.s](palindrome.s) adds two assembly-only entry points to
the length library. palindrome_check uses strlen on x0 and preserves
x0 and x1. Palindrome.check scans x1 directly and saves all integer
scratch registers. Both return carry set for a mismatch, clear for a
match. This is a private convention outside standard AAPCS64 result
passing. Branch on carry immediately after a direct call, as in the
[palindrome example](../../examples/tui/palindrome/README.md).

## In-place ASCII case

The [x86_64 case family](../../../x86_64/lib/strings/README.md)
and identical NASM pairs in examples/conversion-routines and
snippets/Conversion-routines/Strings supply these routines. Pass
writable NUL-terminated bytes in x0. Each returns the original x0,
transforms only ASCII letters and leaves the terminator and suffix
alone. No locale, allocation or error return. Avoid linking the
historical names in place of libc single-character functions.

| Symbol selection | Implementation |
|---|---|
| toupper, tolower, switchcase | Preserve integer registers and advance separate load and store cursors |
| Add _gpr | Scalar unsigned comparisons and Boolean masks |
| switchcase_branch | Two unsigned range branches from the earlier XMM example |
| Add _xmm | One 16-byte NEON vector |
| Add _ymm | Two NEON vectors per 32-byte block |
| Add _zmm | Four NEON vectors per 64-byte block |

The suffixes identify historical widths. All packed paths require
HWCAP_ASIMD. Callers must check it before selecting them. The
[shared implementation](../../include/macros/ascii_case.inc) peels bytes
to alignment and checks the unsigned minimum in each vector before
storing. A block containing zero is processed bytewise. Allow readable
aligned blocks through the terminator. High-bit bytes pass unchanged.
The corrected lowercase operation tests uppercase input.

Use `make case-check` for case.a, case.so and probe inspection and
`make case-test CASE=ymm` to select one family. Choices are legacy,
branch, gpr, xmm, ymm, zmm and all. `make test-all` checks both builds.
QEMU replaces the x86-only SDE selection. The archive-linked harness
passed 8,645 cases per symbol per build, including all byte values,
64 start offsets, a protected following region, before and after guards,
pointer results, SP and x19–x29 checks and legacy x1–x3 preservation.

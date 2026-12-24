# Bytewise palindromes

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/palindrome level Test`.
The first string passes and the second fails. Comparisons are case
sensitive and include spaces. Empty and one-byte strings pass.

The [subtree example](../../../../x86_64/examples/tui/palindrome/README.md)
uses strlen and writes usage to stderr. `make VARIANT=archive` selects
the inline scan and stdout usage of Agguro’s
nasm-archive/examples/basics/palindrome.asm. Both [predicates](../../../lib/strings/palindrome.s)
return a mismatch in t6 (one for mismatch, zero for a palindrome). The caller consumes that flag immediately.
Exit 0 after display or 1 on write failure.

`make variants` checks both release and debug builds against eleven
byte strings including empty, non-UTF-8 and long arguments, plus usage
and failed output.

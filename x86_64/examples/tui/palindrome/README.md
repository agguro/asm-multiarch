# Palindrome by Agguro

Use make and ./build/release/subtree/palindrome level Test to get:

    level is a palindrome.
    Test is not a palindrome.

Comparisons are case-sensitive, byte for byte, including spaces. Empty
and one-byte inputs are palindromes. No arguments prints usage, to stderr
by default or stdout with make VARIANT=archive. Exit 0 after display,
1 on a returned output error.

The NASM and review versions used RSI with an inline byte scan. The
subtree and staging used RDI and strlen. Both [carry conventions](../../../lib/strings/README.md#carry-based-palindrome-predicates)
are exercised, keeping their original usage messages. The older zero-pair
loop could read outside the argument; both now test before reading.
The aligned argument loop uses [print_stringz](../../../lib/io/README.md).

Make variants ran both release and debug with both selections and switched
back. Each passed 11 byte-string comparisons, usage and a write failure.
Other targets: check, test, smoke, debug, release, size, disasm and clean.

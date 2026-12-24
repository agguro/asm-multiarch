# Two greetings from one write sequence

Karsten Scheibler, 2004-AUG-09, https://asm.sourceforge.net/articles/smc.html.
AMD64 rewrite by agguro, 2023-OCT-21.

Run `make test-all` or `build/release/smc_example1`. The first greeting
runs in place. The example copies just the fixed write sequence, appends
RET, changes the message and length and calls the copy. The original NASM
version changes an absolute eight-byte pointer. The staging PIE uses LEA
but retains the eight-byte edit. This static PIE updates the actual
four-byte displacement relative to the copied instruction.

The dedicated 4096-byte page is writable during preparation and then
readable and executable. No externally supplied code is used. Tests
check both messages and use strace to deny the program's mprotect
and verify the error path. There is no interpreter making earlier calls.

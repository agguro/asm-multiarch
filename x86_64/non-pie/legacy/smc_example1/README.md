# Copy and change a greeting on i386

Karsten Scheibler, 2004-AUG-09, https://asm.sourceforge.net/articles/smc.html.
The subtree example copies the write sequence, appends a RET and replaces
its immediate address and length. The absolute 32-bit operands require
a fixed ELF32 layout. Unlike the 64-bit PIE variant they need no relative
displacement calculation. The separate page is writable during preparation
and becomes read-execute before the call. No writable executable mapping
is requested.

Run "make test-all" for both modes under qemu-i386. The test compares
both lines with expected.txt. This session cannot run native i386 tests.

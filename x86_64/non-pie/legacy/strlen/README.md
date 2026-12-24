# Linux i386 string length

Agner Fog's 2008-07-06 strlen32.asm and strlenSSE2.asm from
nasm-archive/manuals/Agner-Fog/asmexamples are 32-bit MASM procedures,
not standalone ELF programs. The corresponding nasm-review files retained
the underscore. This AT&T port exports both strlen and _strlen as aliases,
preserves the original GPL notice and keeps the algorithms independently
selectable. The Linux AMD64 alternative is in ../../../lib/strings;
the Windows ABI in the original commentary is outside the Linux scope.

Use GNU binutils with ELF i386 support. The test process uses absolute
addresses for its page-aligned test fixture and direct int 0x80 syscalls;
it is an explicitly non-PIE static ELF32, not a 64-bit executable.
The callable routine alone does not require the fixture or a fixed address.

- `make VARIANT=scalar test`: 386 integer search in aligned 4-byte words;
  mask skipped bytes to ones and locate the first zero by subtraction.
- `make VARIANT=sse2 test`: SSE2 required. Compare 16 bytes at once and
  shift away false matches in the initial PMOVMSKB mask.
- `make VARIANT=sse2 RUNNER=qemu-i386 test` (or scalar) for emulation.
- `make VARIANT=scalar check disasm size` for static inspection only.
  Default target builds build/scalar/test; run it directly or use smoke.
  Use `make clean` to remove both output directories.

Link only one build/VARIANT/strlen.o. Pass a readable NUL-terminated
pointer on the cdecl stack, caller cleanup. EAX returns bytes before NUL.
See [source](strlen.s) for clobbers and full-block readability constraints.
Both variants exited 0 natively and under qemu-i386 for lengths 257 down
to 0, checking register preservation and an inaccessible following page.
Exit 1 indicates a mismatch, 2 a failed mprotect; a fault is a test failure.

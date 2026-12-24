# Five-second delay

The standalone Linux AMD64 PIE prints a message, waits five seconds and
prints the second message. No arguments or input; no libc. Exit status
is zero on success or one on a returned I/O or sleep error.

    make
    ./build/release/sleep

Expected output, with one newline after each line:

    sleeping for 5 seconds...
    back up and running.

The original 9ed3809f0 sleep.asm was a complete program, not another copy
of the callable sleep function as suggested by staging. This replaces
its NASM include macros and global timespec with [sleep](../../../../lib/system/README.md)
and [write_span](../../../../lib/io/README.md). See the Makefile for
the native timespec include and [PIE rules](../../../../common/pie.mk).

Use make check for static checks; make test or make smoke executes the
full delay for the selected MODE. Use make release, make debug or make
test-all. Both stripped and DWARF builds passed exact stdout, elapsed
time (at least five seconds) and a read-only stdout error test. The
original debug recipe ran a profiler automatically; make profile runs
the installed Valgrind Callgrind explicitly, writing only under build/.
It was run successfully. Use make size, make disasm and make clean.

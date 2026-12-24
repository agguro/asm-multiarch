# Hello world across object files

Run make and ./build/release/hello-functions. Output is "Hello world!"
plus newline; exit 0 on success or 1 on write failure. No input, CRT or
external libraries. The caller passes a pointer and a byte count, not
the three arguments required by Linux write.

The archive's Automake project, review and staged versions split the
entry point from print. The [print](../../../lib/io/print.s) adapter
now tail calls [write_span](../../../lib/io/write_span.s) for checked
output. Its public register interface is unchanged.

Try make check, make test, make smoke or make test-all. Use make release
(also no-debug), make debug, make disasm, make size and make clean.
Make automake-test copies only the maintained input files beneath build/,
runs autoreconf and configure there, assembles and links with GNU as/ld,
and checks the original debug and no-debug recipes separately. It does
not install anything. All four native paths passed exact output and
a read-only stdout error case.

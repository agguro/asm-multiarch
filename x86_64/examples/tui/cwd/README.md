# Current working directory

Run make and ./build/release/subtree/cwd. No input is required. The
subtree path grows the break in 64-byte steps, uses [strlen](../../../lib/strings/README.md)
and writes the physical directory plus newline. Use make VARIANT=archive
and ./build/release/archive/cwd for the NASM 16-byte growth algorithm.
It deliberately writes the raw getcwd count, including a zero byte before
the newline. Both use [write_span](../../../lib/io/write_span.s).

The original archive/review retried all errors. The subtree and staging
retry ERANGE only. Both variants now check the exact requested break,
distinguish path and memory errors and restore the initial break before
exiting. Exit 0 on success, 1 on error. Use this brk example only as a
standalone process, never alongside another heap manager.

Make check inspects the ELF. Make test or make smoke runs the selected
variant. Make variants tested both release and debug, switching back to
the default. Both passed five native cases including a path longer than
180 bytes, whitespace, embedded newline and failed stdout. Use make
debug, make release, make disasm, make size or make clean as needed.

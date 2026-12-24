# CGI request reader

These RV64GC LP64D helpers factor the [hexdump](../../../nasm-archive/projects/hexdump/hexdump.asm)
and raw POST viewers as in the [x86_64 library](../../../x86_64/lib/cgi/README.md).

* [cgi_lookup](environment.s) takes envp in a0, a key including the equals
  sign in a1 and its positive byte length in a2. It returns a borrowed
  pointer to the first value in a0 or null. Clobbers a0, a3–a7.
* [cgi_read_post](post.s) takes envp in a0, an unsigned 32-bit limit in a1 and a
  POST requirement in a2. A nonzero a2 requires an exact method match.
  a0 returns 1 for method mismatch, 2 above the limit, 3 for other errors.
  On success a0 is zero, a1 is the original break and body address, a2 is
  the byte count and a3 points to the environment length text. Four writable
  zeros follow the data. Volatile registers may change. The caller
  must own the program break exclusively and restore it to a1 after use.

Use [the cross tools](../../README.md) with `make` for cgi.a and cgi.so
under build/release/default. Run `make check`, `make test-all` or
`make clean`. The archive-linked QEMU probe passed seven synthetic
method, size, padding and pipe cases in release and debug builds.

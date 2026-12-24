# CGI request reader

These Armv8-A AAPCS64 helpers factor the [hexdump](../../../nasm-archive/projects/hexdump/hexdump.asm)
and raw POST viewers as in the [x86_64 library](../../../x86_64/lib/cgi/README.md).

* [cgi_lookup](environment.s) takes envp in x0, a key including the equals
  sign in x1 and its positive byte length in x2. It returns a borrowed
  pointer to the first value in x0 or null. Clobbers x0, x3–x7 and NZCV.
* [cgi_read_post](post.s) takes envp in x0, an unsigned limit in w1 and a
  POST requirement in w2. A nonzero w2 requires an exact method match.
  w0 returns 1 for method mismatch, 2 above the limit, 3 for other errors.
  On success w0 is zero, x1 is the original break and body address, x2 is
  the byte count and x3 points to the environment length text. Four writable
  zeros follow the data. Volatile registers and flags may change. The caller
  must own the program break exclusively and restore it to x1 after use.

Use [the cross tools](../../README.md) with `make` for cgi.a and cgi.so
under build/release/default. Run `make check`, `make test-all` or
`make clean`. The archive-linked QEMU probe passed seven synthetic
method, size, padding and pipe cases in release and debug builds.

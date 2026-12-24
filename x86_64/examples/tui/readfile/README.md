# Bytewise file reader

On Linux AMD64 run `make` then `build/release/subtree/readfile README.md`.
For the NASM/review carry-chain errno formatter run
`make VARIANT=archive debug` and `build/debug/archive/readfile README.md`.
The subtree/staging variant rotates four bits and masks instead. Both
use GNU as, ld, linux/file.inc and write_span, without a C runtime.

Pass a regular file. The program reads one byte at a time up to the
initial fstat size, stopping early at EOF. It appends LF after a complete
nonempty file, even if the last byte was LF. Empty files produce nothing.
This is not a stream reader for pipes or virtual files with zero size.

The original zero-byte reservation, stale argument flags and size underflow
are corrected. Usage and uppercase hex diagnostics remain on stdout.
Exit codes: success 0, I/O failure 1, argument count error 2.

`make variants` passed ten Python 3 cases per release and DWARF build:
two usage errors, absent/overlong/looping paths, four synthetic files
including embedded NUL and 4352 bytes, and /dev/full output failure.

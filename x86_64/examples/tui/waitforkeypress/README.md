# Wait for any input byte

The prompt is `Press any key to exit...`. The subtree prints LF. The archive prints LF and four NUL bytes, preserved with a fixed output span. A five-byte read may absorb an escape sequence, but a sequence can also span reads.

These are terminal bytes. Modifier keys alone may send nothing. The
program keeps the existing CR translation and signal processing.
It saves the Linux termios image, disables canonical input and echo,
sets VMIN to one and VTIME to zero, then restores the saved image
before the final write. EOF before success and I/O errors exit 1.
HUP, INT, QUIT, PIPE, TERM and TSTP trigger a restoration attempt and
exit with 128 plus the signal number. TSTP therefore ends the demo.
SIGKILL cannot be handled. Use `stty sane` if necessary.

## Build and run on Linux AMD64

GNU make, as and ld build a CRT-free PIE using the shared
[keyboard entry code](../../../include/macros/key_wait.inc) and
[write_span](../../../lib/io/write_span.s).

```sh
make VARIANT=subtree
./build/release/subtree/waitforkeypress
make VARIANT=archive
./build/release/archive/waitforkeypress
make -j4 variants
```

The default subtree reads one byte at a time. The archive reads up to
five. Both avoid the original eight-byte store into five bytes.
Use `MODE=debug` for DWARF. The variants target runs both modes
and switches back to the default. Native Python 3 tests passed on
private PTYs (including SIGINT), pipes and temporary files. They check
exact output, EOF, failed writes, read widths and termios restoration.

## Source history

- `nasm-archive/examples/basics/waitforkeypress.asm` and its directory Makefile
- `nasm-review/examples/basics/waitforkeypress.s` retains the archive read width
- `x86_64/tui/basics/waitforkeypress/waitforkeypress.s` and
  `x86_64_consolidated/tui/waitforkeypress/waitforkeypress.s` use single-byte reads

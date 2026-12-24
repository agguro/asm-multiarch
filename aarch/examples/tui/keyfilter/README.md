# Display input bytes in hexadecimal

Use `make` and `printf 'aQUIT' | qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/keyfilter`.
After the banner expect “61 51 55 49 ” and LF. The rolling word keeps
the last four bytes even across 16-byte reads and consumes the final T
before display. CSET and MADD adjust each nibble for the ASCII letter gap.

Use `make VARIANT=archive` and send Escape to end the archive filter.
It reads up to 64 bytes, separates nibbles into adjacent bytes, applies
a combined ASCII bias, corrects each digit and reverses the pair for a
little-endian store. ESC prints 1B followed by LF. Cursor sequences
can begin with ESC. This 2011 example by Agguro credits section 11.7
of the FreeBSD Developers’ Handbook. Both NASM copies in examples/basics
and projects/Keyfilter are mapped via the [x86_64 example](../../../../x86_64/examples/tui/keyfilter/README.md).

Both process every byte through the marker. EOF finishes with LF.
I/O errors exit 1. The [keyboard entry](../../../include/macros/key_wait.inc)
restores terminal settings on completion and handled signals. Ctrl-C
ends the program. Forced termination can require `stty sane`.
`make variants` tests all 256 bytes, EOF, failed writes, split markers
and private PTY restoration under QEMU in release and DWARF modes.

# Keyfilter

Display the bytes received on stdin as uppercase hexadecimal. A terminal
can translate special keys or send multiple bytes for a single key.
With Linux AMD64, GNU make and binutils, try both CRT-free PIEs locally.

```sh
make VARIANT=subtree
printf 'aQUIT' | ./build/release/subtree/keyfilter
make VARIANT=archive
printf 'a\033' | ./build/release/archive/keyfilter
make -j4 variants
```

The default subtree version prints `61 51 55 49 ` followed by LF after its
banner. It reads up to 16 bytes, shifts each into a rolling four-byte word
and stops before displaying the final T of QUIT. Each nibble uses SETGE
and multiplication by seven to skip the gap between 9 and A.

The archive version prints `61 1B` followed by LF after its banner. Escape
also starts cursor-key sequences, so these end the filter too. A shift
splits the byte between AH and AL. Both digits receive the ASCII bias,
then conditional corrections and a byte rotation for a little-endian
store. Both archive recipes use DWARF. Select `MODE=debug` for symbols.

The archive read up to 64 bytes but displayed only the first, and reused
stale data at EOF. Here each returned byte through ESC is processed.
EOF ends either stream with LF. Errors exit 1. The shared
[terminal entry code](../../../include/macros/key_wait.inc) saves and
restores termios and calls [write_span](../../../lib/io/write_span.s).
Ctrl-C interrupts the program without displaying its code. As with the
[keyboard wait](../waitforkeypress/README.md), forced termination can
leave a terminal needing `stty sane`.

## History and tests

The 2011 Agguro example credits section 11.7 of the FreeBSD Developers’
Handbook. The keyfilter.asm files in `nasm-archive/examples/basics` and
`nasm-archive/projects/Keyfilter` differ only in formatting and an empty
comment. The corresponding nasm-review files retain the ESC algorithm.
`x86_64/tui/basics/keyfilter/keyfilter.s` and
`x86_64_consolidated/tui/keyfilter/keyfilter.s` implement the QUIT version.

The variants target passed native Python 3 checks in release and debug,
then switched back to subtree. These cover every byte value, EOF, escape
sequences, an output error and private PTY restoration. Waiting for each
code separately forces the rolling match to span reads.

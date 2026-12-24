# Bounded stdin echo

Run `make` and `build/release/subtree/inputdemo` on Linux x86-64.
`make VARIANT=archive debug` builds `build/debug/archive/inputdemo`.
Both GNU as / ld PIE builds use lib/io/write_span for stdout.

The archive and NASM review use a sixteenth slot to drain overflow.
The subtree and consolidated translation use a dedicated scratch byte
and shorter prompt. Both retain GunnerInc’s drain idea but now read one
byte at a time to avoid consuming the next line. EOF ends the loop.
Instead of fixed-size NUL padding or a misplaced newline, both echo
up to 15 bytes (not Unicode characters) followed by exactly one LF,
even on empty input. Read or reported write errors exit 1.

`make variants` passed nine native cases per variant in release and
DWARF builds, including unread suffixes, EOF during overflow, embedded
NUL and a directory descriptor. Requires Python 3 and GNU binutils.

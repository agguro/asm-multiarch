# Echo the first 15 bytes

Use `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/inputdemo`.
The default [subtree version](../../../../x86_64/examples/tui/inputdemo/README.md)
uses a short prompt and separate discard byte. `make VARIANT=archive`
keeps the longer prompt and sixteenth drain slot from
nasm-archive/examples/basics/inputdemo.asm, credited to GunnerInc.

Both Armv8-A programs read until LF or EOF, preserving any following
line even when input is piped. The echo contains up to 15 bytes plus
one LF. Embedded NUL counts as a byte. A reported read or write error
exits 1. `make variants` checks both builds in release and DWARF,
including unread suffixes, overflow at EOF, directory input and failed
output. Listings are placed alongside the objects.

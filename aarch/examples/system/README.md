# Fixed instruction demonstrations

Each program runs only its own built-in instructions, takes no input
and edits at most 64 bytes of an isolated 64 KiB aligned region.
[page.inc](page.inc) changes the region from read-write to read-execute
only after cleaning data and invalidating instructions with barriers.
All editing code runs outside that region. Subsequent edits require
another switch back to read-write. No writable executable pages are
requested. Linux must permit user cache maintenance and the requested
permission changes. QEMU user tests do not establish native cache behavior.

With [cross-binutils and QEMU](../../README.md), use `make` and
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default-0/NAME`
in each example, replacing NAME with the directory name. Use
`make test-all` to compare stdout and exit status in release and debug
and `make clean` to remove local products. DENY=1 deliberately passes
an unaligned region address. The kernel must reject it and the program
must exit one before entering the copy. Normal success exits zero.

# Directory entry fields

Run on Linux AMD64 with GNU make and binutils. Both PIEs open the
current directory read-only and print raw Linux getdents64 records.
Use a scratch directory with trusted filenames. Names are printed
verbatim, including control characters.

```sh
make VARIANT=subtree
make VARIANT=archive
here=$PWD
scratch=$(mktemp -d)
(cd "$scratch" && "$here/build/release/subtree/dirinfo")
(cd "$scratch" && "$here/build/release/archive/dirinfo")
rmdir "$scratch"
make -j4 variants
```

The default subtree version reads 4096 bytes at a time, formats inode,
record length and total in decimal with u64toa, and formats the directory
cookie with u64tohex. Its relative type table has slots for sparse Linux
type codes. Masking to four bits alone would still allow out-of-bounds
access to the old nine-entry table.

The archive version reads 1024 bytes at a time and prints character by
character. Rotating 64-, 16- and 8-bit fields produces 16, 4 and 2 hex
digits respectively, including the numeric file type. Each field starts
inside the conversion buffer. Reversing the low four type bits packs
the nine documented codes into consecutive slots. Both variants check
the index and use “unknown” for unsupported codes.

The next entry column is an opaque filesystem cookie. Only the record
length advances the cursor. Each record is copied after checking its
extent and scanned for a bounded name terminator. Unlike both historical
versions, reads continue until EOF. Total length counts all batches.
I/O and record errors exit 1.

## History and tests

The archive sources are `nasm-archive/examples/basics/dirinfo.asm`,
its directory Makefile and `nasm-archive/includes/sys/dirent.inc`.
`nasm-review/examples/basics/dirinfo.s` preserves the rotated format.
`x86_64/tui/basics/dirinfo/dirinfo.s` and
`x86_64_consolidated/tui/dirinfo/dirinfo.s` share the mixed radix version.
Both use [write_span](../../../lib/io/write_span.s) here. The default
also uses the [conversion library](../../../lib/conversion/README.md).

The variants target passed native release and DWARF tests and a switch
back to subtree. Python 3 uses libc getdents64 with an independent 32 KiB
buffer to check complete output for empty, mixed and multi-batch fixtures.
Cases cover a dangling link, FIFO, directory, 255-byte name, non-UTF-8
and newline bytes, and a failed write. Use `MODE=debug` for DWARF.

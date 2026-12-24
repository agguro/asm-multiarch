# Inspect Linux directory records

Use a scratch directory with trusted filenames. Names including control
bytes are printed verbatim. Build with `make`, then from the scratch
directory invoke `qemu-aarch64 -L /usr/aarch64-linux-gnu` with the
absolute path to build/release/subtree/dirinfo.

The [subtree version](../../../../x86_64/examples/tui/dirinfo/README.md)
uses 4096-byte reads, decimal inode and length fields, a hexadecimal
directory cookie and a sparse type table. `make VARIANT=archive`
selects the 1024-byte batches, byte writes and rotated fixed-width
hexadecimal of nasm-archive/examples/basics/dirinfo.asm. Its four-bit
type reversal uses RBIT and a shift for the packed table. Both check
indices and map unknown values to “unknown”.

The layout follows nasm-archive/includes/sys/dirent.inc. Only d_reclen
advances the cursor. Each record must fit before copying and contain
a terminated nonempty name. Total length covers every batch through EOF.
Malformed records and I/O errors exit 1.

`make variants` compares exact output against independently decoded
32 KiB getdents64 batches for empty, mixed and large temporary directories
in release and DWARF. Tests include a FIFO, dangling symlink, long names,
non-UTF-8 bytes, embedded newline and failed output.

# Wait for Enter

After “Press ENTER to exit...” scan every returned byte for LF, even in a paste. Both variants print one newline.
The [x86_64 example](../../../../x86_64/examples/tui/waitforenterkeypress/README.md)
and nasm-archive/examples/basics/waitforenterkeypress.asm supply the variants.

Use `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/waitforenterkeypress`
for one-byte reads. `make VARIANT=archive` selects five-byte reads
which can consume bytes after a match. Modifiers alone may send no bytes.
The [shared entry](../../../include/macros/key_wait.inc) preserves CR
translation and signal processing, disables canonical mode and echo,
sets VMIN to one and VTIME to zero, then restores the saved settings
before final output. Errors and early EOF exit 1.

HUP, INT, QUIT, PIPE, TERM and TSTP attempt restoration and exit with
128 plus the signal number. TSTP ends this program. SIGKILL cannot be
handled. Use `stty sane` if needed. `make variants` checks both builds
in release and DWARF with private PTYs, SIGINT, EOF, failed writes and
temporary file offsets to distinguish the two read widths.

# GPM coordinates

`make variants` runs release and DWARF tests using only a temporary
./gpm.sock. The client sends the original 16-byte registration, polls
both stdin and the Unix stream, echoes keyboard bytes and prints the
32-bit event type and signed 16-bit coordinates. The backwards DIVU
formatter reserves space for the minus sign. Tests include split and
coalesced records, keyboard service during a split, signed extremes,
zero, truncation and clean EOF.

The subtree and staging programs assume 26-byte records. CONFIG=legacy
preserves this layout and their event bits. The default CONFIG=native
uses 28 bytes as observed in the host x86 libgpm.so.2 Gpm_GetEvent
read call. The [poll loop](../gpm.inc) accumulates fragments without
blocking keyboard input. Neither libgpm nor curses is linked.

Run `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/native/gpm_mouse_client` from a fixture directory.
The explicit `--console` option selects /dev/gpmctl for an already
authorized disposable virtual console with GPM. Move the pointer,
compare the reported positions and end stdin. Live console operation
was not tested. No privileges or daemon changes are needed for fixtures.

The [x86 fixtures](../../../../x86_64/examples/mouse/gpm_mouse_client/README.md) passed under
QEMU for all four builds. The native configuration name refers to
the 28-byte record format. Only synthetic events were used.

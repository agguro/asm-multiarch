# Redirect stderr through a private FIFO

The archive IPC and ExtXTerm and redirect-stdout-and-stderr projects
use process entry. CONFIG=start preserves it. The lower-case extxterm
project supplies a returning main. CONFIG=main uses the shared
[startup adapter](../../../lib/system/start_main.s). CONFIG=fixed adds
an ET_EXEC link without an interpreter for the historical -no-pie option.
Its build also checks a PIE for comparison. The project credits Evan
Teran’s edb debugger. See [source history](../../../../x86_64/examples/ipc/extxterm/README.md).

Use `make variants` to build release and DWARF with RISC-V 64 binutils.
All six passed QEMU user tests with -p, host /usr/bin/tty, a fresh PTY
and disposable directory. Checks cover invalid input, collision refusal,
stdout and stderr destinations, failed writes and cleanup. The parent
uses ppoll with a three-second timeout, validates a newline-terminated
/dev/pts/number and redirects descriptor 2 with dup3.

Use only a private empty directory. The optional -x DISPLAY=:N path
requires /usr/bin/xterm and a dedicated isolated Xvfb display. It passes
just DISPLAY and PATH. Inspect the held TERMINAL window for stderr and
the launching console for stdout, then close the window. This path was
not run because xterm is absent. Never use a real desktop.

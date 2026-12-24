# Detect a terminal or open a GTK window

Both archive directories, `nasm-archive/projects/IsaTTy` and
`nasm-archive/projects/isatty`, contain identical isatty.asm files.
Their Makefiles place libc in different parts of the same GTK 3 link.
The matching nasm-review projects differ only in provenance. This version
keeps the RIP-relative data and GOT callback of
`x86_64_consolidated/tui/isatty/isatty.s`.

On Linux AMD64, TCGETS success on stdin selects the terminal path.
It scans envp for the ten-byte prefix `TERM=linux`, including matches
such as `TERM=linux-m`. A bounded byte comparison stops at a mismatch
without reading past short strings. The historical messages are a
heuristic. TERM cannot establish whether X is running.

Build with GNU binutils, make, GTK 3, GObject and libc installed.
From an interactive terminal run

```sh
make
TERM=linux ./build/release/isatty
TERM=xterm ./build/release/isatty
```

Expect `isatty from a 'real' terminal` and
`isatty from a terminal session on X-server` respectively.
With non-terminal stdin the program tries GTK, returns 1 if initialization
fails, or opens “isatty from GUI” until its destroy signal quits gtk_main.

`make test-all` passed eight Python 3 checks per release and debug build
using private PTYs, a failed write and a pipe without a display.
`make gui-test` and `make MODE=debug gui-test` require Xvfb, xauth,
xdotool and libX11. They use a temporary home and private display,
look for the child's mapped title, send WM_DELETE_WINDOW and require a clean exit.
Window behavior was verified for both builds under Xvfb, including title,
visibility, WM_DELETE_WINDOW and zero exit with empty application logs.

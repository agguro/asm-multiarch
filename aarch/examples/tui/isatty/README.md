# Classify stdin or open a GTK 3 window

The identical archive projects IsaTTy and isatty by agguro (17 April
2021) and the [x86_64 port](../../../../x86_64/examples/tui/isatty/README.md)
use TCGETS on stdin. The Armv8-A Linux entry retries EINTR. On a
terminal it compares the first ten bytes of each environment string
against TERM=linux, stopping at the first mismatch. This includes
linux-m. The original console and X-server messages describe a heuristic.
TERM cannot prove a display is running.

For other input gtk_init_check selects a window titled “isatty from GUI”
or status 1 when no display is available. The AAPCS64 signal connection
passes the address of gtk_main_quit through the GOT. Closing the window
or writing a complete classification exits 0. Failed output exits 1.

Use `make link` with target GTK 3, GObject and libc, then
`TERM=linux qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/isatty`
on a terminal. `make gui-test` uses private Xvfb. The actual link failed
here because target libgtk-3.so.0 and libgobject-2.0.so.0 were missing.
No window test ran.

`make test-all` inspected both release and debug objects and checked
eight cases per build under QEMU with a separate [initialization failure
fixture](unavailable.s) linked to target libc. Six private PTY cases
cover short strings, prefixes, missing TERM and misleading argv. A
read-only stdout and pipe cover write and simulated display failures.

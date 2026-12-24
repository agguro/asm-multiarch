# Redirect stderr through a terminal FIFO

`make variants` checks three links in release and DWARF builds. The
archive IPC example, redirect-stdout-and-stderr, ExtXTerm, subtree and
staging versions use a process entry point. `CONFIG=start` supplies
that entry and exits explicitly. The lower-case extxterm project has
a returning main. `CONFIG=main` uses the shared startup adapter and
`CONFIG=fixed` retains the -no-pie option for historical comparison.
No fixed address is needed for the default build. The project credits Evan Teran’s
edb debugger.

Always use a private empty working directory. The program creates an
owner-only xterm_fifo there and refuses collisions. It forks, polls for
up to three seconds for a newline-terminated /dev/pts/number, opens
the terminal without acquiring it, redirects descriptor 2 with dup2,
writes both messages, waits and removes the FIFO. No arguments returns
1. The tests use `-p` with /usr/bin/tty connected to a disposable PTY.
They check both destinations, collisions, failures and cleanup.

For the graphical path, use a host with /usr/bin/xterm inside an isolated
Xvfb session. From a private temporary directory run the absolute binary
path followed by `-x DISPLAY=:99` using the isolated display number.
Check the TERMINAL window in DejaVu Sans Mono 11 for the stderr message,
check the launching console for stdout and close the held window. The
child gets just DISPLAY and PATH. The hold option keeps the window visible
without the old endless shell loop. No real desktop should be used.

Native PTY tests passed. Graphical xterm
remains untested because the executable is absent.

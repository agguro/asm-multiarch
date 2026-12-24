# Execute a greeting program

Run `make` and `build/release/archive/exeapp1` to fork and execute
[hello](../hello/README.md). Keep the launcher and its helper together.
The [launcher](../exec.inc) resolves its own directory through /proc/self/exe
so a different working directory cannot supply an unexpected program.
The parent waits for that child and returns its status. A failed exec
gives 127 with a diagnostic on stderr.

The archive, review and staging versions pass an empty argument vector.
`make CONFIG=named` builds the subtree variant with hello as argv[0].
Both supply an empty environment. Use `strace -f -e execve` before the
launcher command to see the actual vectors at syscall entry.

`make variants` checks both selections in release and DWARF builds,
including execution from a temporary directory and missing-helper errors.
`make MODE=debug callgrind` profiles the launcher.

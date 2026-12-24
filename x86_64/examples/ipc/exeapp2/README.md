# Execute with arguments

Run `make` and `build/release/subtree/exeapp2`. The program forks, passes
hello and world to [arguments](../../tui/arguments/README.md) and returns
the child status. The null pointer ending argv doubles as the empty
environment vector. The launcher finds the helper beside itself via
/proc/self/exe, independently of the working directory.

The archive and review name the helper arguments, as does the subtree.
`CONFIG=archive` pairs it with the original argument counter that excludes
the program name. The default subtree counter includes it and prints a
trailing space. `CONFIG=staging` also retains the staging spelling ./arguments
in argv[0]. All three build their own helper inside the selection directory.

`make variants` checks exact counts, program names, spaces and missing
helpers for release and DWARF. `make MODE=debug callgrind` profiles the launcher.

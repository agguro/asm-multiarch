# Fork and child status

This 24 August 2014 GNU GPL v3 example from tui/inter-process-communication
adapts [Beej's Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/fork.html).
Build with `make` and try `printf '255\n' | build/release/forkprimer`.

The child prints its PID and parent PID and reads a line. As in the original
and staging versions, each of the first three characters contributes its low
nibble, even for letters. Two shifts and an addition multiply by ten.
Only the low byte of the result survives exit. Thus 256 yields 0 and abc
yields 123. A NUL stops conversion. Surplus bytes drain to newline or EOF.
Empty input gives zero. EOF no longer drops the last character or loops.

The parent waits for that child, checks normal termination and reports the
status byte. A successful demonstration exits with 0. Output from the two
processes can interleave until the wait completes. The shared decimal routine
packs digits into three registers with RCR and extracts them using RCL.

`make test-all` checks both builds with synthetic input. `make MODE=debug
callgrind` profiles the EOF case with separate files per process.

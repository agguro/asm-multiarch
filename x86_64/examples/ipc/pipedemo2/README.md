# A child writes three messages

Run `make` and `build/release/pipedemo2` to print a receipt and three
greetings. The child increments the digit in its private message after
each write. The parent closes its own writer so an incomplete transmission
can reach EOF. It accumulates exactly 27 bytes and reaps the child before
printing anything.

The code follows the documented child-to-parent direction. The archive and
subtree branch labels were reversed. The subtree fixes the one-byte buffer
in the archive, review and staging versions. This port also closes the
actual unused descriptors and tests the system call results explicitly.

`make test-all` checks both builds for exact output and failures with too
few available descriptors or a full output device. `make MODE=debug callgrind`
profiles both processes. `make clean` removes local build files.

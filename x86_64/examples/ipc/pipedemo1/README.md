# Three records in one pipe

Run `make` and `build/release/pipedemo1` to see three numbered greetings.
One process writes three eight-byte records, closes its writer and reads
each record back. A pipe has no message boundaries. The [reader](../../../lib/io/read_exact.s)
accumulates short reads. This tiny payload fits in the pipe. A large
single-process write before reading could block indefinitely.

The archive, review and staging versions used the newline value as a
pointer. The subtree uses actual newline storage. Here it follows the
eight-byte receive area, so one write prints a complete line.
Pipe creation errors use the archive wording on stderr.

`make test-all` checks both builds, including descriptor exhaustion in
the subprocess and failed output. `make MODE=debug callgrind` profiles
the program. `make clean` removes the build directory.

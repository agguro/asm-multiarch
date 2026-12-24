# A sentence across fork

This 24 August 2014 example follows [Beej's Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
The subtree version carries GNU GPL v3. Run `make` and
`build/release/archive/pipedemo5` for the archive, review and staging
messages including the parent's wait and completion notices.
`make CONFIG=quoted` builds the shorter subtree dialogue under
build/release/quoted with the received sentence in double quotes.

The child writes a fixed sentence into the pipe. Both processes close
unused ends and the parent checks the child status. The receiver reserves
exactly the payload length inside its report, correcting the archive's
1024-byte request into 1022 bytes. A single write keeps the report intact.

`make variants` checks both layouts and modes, failure cases and only
the ordering guaranteed by the transfer and wait. Use `make MODE=debug
callgrind` for profiles of both processes.

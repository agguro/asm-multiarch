# Pipe descriptors and scatter/gather output

This GNU GPL v3 example from 24 August 2014 follows
[Beej's Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
Use `make` and `build/release/vector/pipedemo4` for the archive, review
and staging approach. Seven iovec entries describe two labels, two
descriptor numbers, opening text, received bytes and closing text.
A single writev emits them after the transfer. Short output is an error.

`make CONFIG=separate` builds the subtree approach in build/release/separate.
It announces each operation before performing it and prints the received
sentence afterward. Both use the subtree's rotate-through-carry conversion
shared with forkprimer, extending the archive's single-digit display.
The reader fills a buffer sized to the known payload.

`make variants` checks both layouts in release and DWARF builds with low
and multi-digit descriptors, allocation failure and failed output.
`make MODE=debug CONFIG=separate callgrind` profiles the sequential writes.

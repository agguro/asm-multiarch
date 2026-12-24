# Named pipe peers

`make` builds speak and tick together. Use `make test-all` for bounded
release and DWARF tests in disposable directories. For manual use,
run build/release/tick/tick and build/release/speak/speak by absolute
path from two terminals in the same private empty directory. Each waits
for the other to open fifo-buffer. Either may start first.

These [Beej FIFO examples](http://beej.us/guide/bgipc/output/html/multipage/fifos.html)
share the subtree's 300-byte buffer size and three decimal divisions
with leading zero suppression. The writer strips line feeds and reports
each transfer. An empty line or EOF finishes input. A long line is split
into chunks without losing the last byte. The reader reports actual read
sizes and prints a final zero-byte record. FIFO reads may combine writes.

The creator requests mode 0600 and unlinks the FIFO on ordinary exit.
Existing regular files and symlinks are rejected. Only run with trusted
peers. An interrupted session can leave the FIFO in the test directory.
Tests synchronize messages, cover both startup orders, one through three
decimal digits, exact capacity, EOF without LF and file collisions.

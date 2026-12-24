# Two different pipe demonstrations

`make` builds the archive variant. Run `build/release/archive/pipedemo6`
to stream one byte per write and read. The child closes its writer before
waiting for an acknowledgment. The parent sees EOF, prints the end marker
and echoes the final newline through a second pipe. Closing unused ends
is essential to avoid a deadlock. This matches the review and staging
algorithm and retains the archive's [synchronization reference](http://stackoverflow.com/questions/12649170/c-pipe-parent-to-read-from-child-before-child-ends).

`make CONFIG=pipeline` builds the 24 August 2014 GNU GPL v3 subtree
example based on [Beej's Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
It runs /bin/ls and /usr/bin/wc -l in the current directory with empty
environments. A supervisor reaps both commands and checks both statuses.
dup2 redirects the streams without a close/dup gap. This counts output
lines, so a filename containing a newline can contribute multiple lines.

`make variants` checks both modes of both programs. The pipeline test uses
a disposable directory under build with synthetic names only. The archive
test compares the entire paragraph and marker with expected.txt. Both
check pipe exhaustion and output failure. `make MODE=debug callgrind`
profiles the byte stream. `make clean` removes local builds.

# pipedemo6 on RISC-V 64

Select an acknowledged byte stream or a supervised command pipeline.

CONFIG=archive follows nasm-archive/examples/interprocess-communication/pipedemo6.asm
and its [synchronization reference](http://stackoverflow.com/questions/12649170/c-pipe-parent-to-read-from-child-before-child-ends).
The child closes its writer before waiting for a reply. The parent reads
one byte at a time until EOF, prints the marker and echoes the final
newline on a second pipe. Tests compare all bytes with expected.txt.

CONFIG=pipeline preserves the GNU GPL v3 subtree example dated 24 August
2014, based on [Beej’s Guide to IPC](http://beej.us/guide/bgipc/output/html/multipage/pipes.html).
RISC-V 64 dup3 redirects streams. The supervisor reaps both commands.
The emulated launcher runs host /bin/ls and /usr/bin/wc -l in the current
directory with empty environments. Use only a disposable directory with
synthetic files. It counts lines, so embedded newlines can affect counts.
Tests exercise 0, 3 and 23 visible entries plus a hidden file.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/pipedemo6/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF RV64GC Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.

# CGI hex dump

Build with `make` and pipe a synthetic request to the executable.

```sh
printf abc | env -i REQUEST_METHOD=POST CONTENT_LENGTH=3 build/release/hexdump
```

The archive project, GNU-as review and staging version use 32 bytes per
row and a 1 MiB body limit. The shared [two-pass renderer](../dump.inc)
retains this project's separate DL mask and DH shift for uppercase hex.
The [smaller viewer](../rawpostdata/README.md) instead splits AX, uses
16 columns and accepts 5120 bytes. Both map nonprintable characters to
dots in the left panel and preserve all bytes in the right panel.

The reader skips argv and its terminator before locating POST metadata.
It checks decimal lengths and loops over partial reads. Empty requests
produce empty panels. Each HTML character reference ends with a semicolon.
The response buffer reserves nine bytes per input byte plus two breaks
per complete row and fixed markup. Over-limit requests return the original
size warning. Other methods exit silently. Invalid or short input and write
errors return status 1.

`make test-all` checks release and DWARF builds against synthetic requests
through the limit and verifies failure paths. `make install` stages the
binary and multipart form locally. No server or browser is needed.

# Form fields to JSON

The [NASM archive](../../../../nasm-archive/examples/common-gateway-interface/parsejsonobject.asm),
review, staging and both subtree examples convert separators during a
single scan. This port uses [cgi_read_post](../../../lib/cgi/README.md)
and [write_span](../../../lib/io/README.md) with the
[maintained escaping rules](../../../../x86_64/examples/cgi/parsejsonobject/README.md).
Only the first equals sign splits a pair. Repeated keys retain order,
plus becomes space and percent escapes stay literal. Control bytes,
angle brackets and high bytes use six-character escapes. Each high byte
represents U+0080 through U+00FF individually. Use ASCII form encoding.

With [the Armv8-A tools](../../../README.md), run a synthetic request.

```sh
make
printf 'a=1' | env -i REQUEST_METHOD=POST CONTENT_LENGTH=3 qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/parsejsonobject
make test-all
make pristine
```

Expect a text/html header and `{"a":"1"}`. An empty body produces
`{}`. Other methods exit silently. Invalid pairs, bad lengths, more
than 1 MiB or failed output return 1. Both QEMU modes passed the
boundary, escaping and error tests. The program and POST client stage
in the local site directory. No browser or server was used.

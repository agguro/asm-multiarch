# CGI POST fields

The [NASM archive](../../../../nasm-archive/examples/common-gateway-interface/postrequest.asm),
review, staging and both subtree copies use CONTENT_LENGTH alone. This
port follows the [maintained display](../../../../x86_64/examples/cgi/postrequest/)
with [cgi_read_post](../../../lib/cgi/README.md) and
[strlen](../../../lib/strings/README.md). The reader owns brk and takes
only the declared bytes. The length keeps leading zeros. Missing or
invalid lengths, bodies over 1 MiB, short reads and failed writes exit 1.

Use [the Armv8-A tools](../../../README.md) with synthetic form data.

```sh
make
printf 'a=1' | env -i CONTENT_LENGTH=003 qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/postrequest
make CONFIG=basics
printf 'a=1' | env -i CONTENT_LENGTH=003 qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/basics/getpostparams
make variants
make pristine
```

The encoded body is escaped as text, then [rendered](../table.inc) as
a table. Repeated names keep their order and plus signs remain literal.
Both names passed QEMU body, table, length and error checks in release
and debug. Matching forms stage locally. No server or browser ran.

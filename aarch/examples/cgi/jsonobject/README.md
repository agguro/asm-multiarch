# CGI JSON object

The [NASM archive](../../../../nasm-archive/examples/common-gateway-interface/jsonobject.asm),
review, staging and tui/cgi versions use value. The basics program uses
avalue. Both return the number 7. The [maintained examples](../../../../x86_64/examples/cgi/jsonobject/)
supply synthetic contact details. This Armv8-A port uses
[write_span](../../../lib/io/README.md) to preserve the text/html header,
spaces and absence of a terminal newline. A failed write exits 1.

Use [the cross tools](../../../README.md) to compare both responses.

```sh
make
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/jsonobject
make CONFIG=basics
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/basics/jsonobject
make variants
make pristine
```

QEMU user release and debug passed exact bytes, GET, POST, parsed JSON
and failed writes for both schemas. `make install` stages the selected
executable and a client supporting both keys in the local site directory.
No browser, server or native Callgrind session ran.

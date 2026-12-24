# Download the linked text section

The [NASM example](../../../../nasm-archive/examples/common-gateway-interface/downloaddata.asm)
and its review, subtree and staging counterparts return their own code
as data.bin. The [maintained version](../../../../x86_64/examples/cgi/downloaddata/)
includes [write_span](../../../lib/io/README.md) by placing main.o first
and using GNU ld's _etext as the end. ELF headers are excluded.

Use [the Armv8-A tools](../../../README.md) with `make` and capture
the response as binary data.

```sh
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/downloaddata >build/release/default/response
make test-all
make pristine
```

The program sends attachment headers and bytes to stdout. Failed
writes exit 1. Both QEMU modes passed GET, POST and failed output checks.
GNU objcopy independently extracted the same 120 code bytes in each.
`make install` stages the client and executable in the local site directory.
No browser, server or native Callgrind session ran.

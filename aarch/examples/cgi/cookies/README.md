# Four dummy cookies

The [NASM response](../../../../nasm-archive/examples/common-gateway-interface/cookies.asm)
and review, staging and tui/cgi versions end the Domain value in .org.
The [basics version](../../../../x86_64/examples/tui/basics/common-gateway-interface/set-cookies/)
uses .be and possessive wording. Domain and Path are cookie names here.
The password literal is synthetic. Use only dummy data.

This Armv8-A port uses [write_span](../../../lib/io/README.md) and
the [maintained HTML clients](../../../../x86_64/examples/cgi/cookies/).
With [the cross tools](../../../README.md), run locally.

```sh
make
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/cookies
make CONFIG=basics
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/basics/setcookie
make variants
make pristine
```

Expect four Set-Cookie lines followed by the HTML content type and body.
Exit 1 indicates an output failure. Release and debug QEMU tests passed
GET, POST, client path and failed write checks for both variants.
`make install` copies the selected executable and GET or POST page under
its local site directory. No browser or server was used. Native Callgrind
was unavailable on this host.

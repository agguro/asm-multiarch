# CGI query string table

The [NASM archive](../../../../nasm-archive/examples/common-gateway-interface/querystring.asm),
review, staging and both subtree copies scan QUERY_STRING. The basics
name is geturlparams. This [maintained approach](../../../../x86_64/examples/cgi/querystring/)
uses [cgi_lookup](../../../lib/cgi/README.md) to match the complete key.
The [renderer](../table.inc) splits each field at its first equals sign.
It escapes angle brackets and keeps repeated keys and encoded text intact.

With [the Armv8-A tools](../../../README.md), use synthetic values only.

```sh
make
env -i QUERY_STRING='a=1&b=2' qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/querystring
make CONFIG=basics
env -i QUERY_STRING='a=1&b=2' qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/basics/geturlparams
make variants
make pristine
```

Expect two table rows. Missing input leaves just the heading and footer.
An empty value produces the no-parameters message. Release and debug
passed seven QEMU cases and failed writes for each name. Both local
sites contain their matching form. No browser or server was used.

# Raw POST viewer

The [subtree version](../../../../x86_64/examples/tui/basics/common-gateway-interface/view-raw-POSTed-data/)
and staging conversion use a 16-byte row and 5,120-byte body limit.
This port retains the [two-pass conversion](../../../../x86_64/examples/cgi/rawpostdata/)
and the packed byte lanes. [dump.inc](../dump.inc) splits a byte into
two nibbles, biases both with 0x3030 and swaps their order with REV16.

With [the Armv8-A tools](../../../README.md), run a synthetic request.

```sh
make
printf abc | env -i REQUEST_METHOD=POST CONTENT_LENGTH=3 qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/rawpostdata
make test-all
make pristine
```

The character panel maps nonprintable bytes to dots. Hex shows the
entire request including multipart framing. [cgi_read_post](../../../lib/cgi/README.md)
owns brk for the request. Oversized bodies get the original warning.
Other methods exit silently. Bad lengths, short reads and failed writes
return 1. Both modes passed QEMU byte, boundary and error tests.
`make install` stages the form and executable locally without a server.

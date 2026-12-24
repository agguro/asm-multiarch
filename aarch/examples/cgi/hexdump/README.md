# CGI hex and character dump

The [NASM project](../../../../nasm-archive/projects/hexdump/hexdump.asm)
and its GNU-as review and staging versions use 32 columns and a 1 MiB
limit. This port follows the [maintained renderer](../../../../x86_64/examples/cgi/hexdump/README.md)
with separate nibble mask and shift operations. [dump.inc](../dump.inc)
renders numeric character references with dots for nonprintable bytes
and a second panel with uppercase hex. It uses [cgi_read_post](../../../lib/cgi/README.md)
and [write_span](../../../lib/io/README.md) with exclusive brk ownership.

Use [the Armv8-A tools](../../../README.md) from this directory.

```sh
make
printf abc | env -i REQUEST_METHOD=POST CONTENT_LENGTH=3 qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/hexdump
make test-all
make pristine
```

Expect 61 62 63 in the second panel. An oversized body gets the original
warning. Other methods exit silently. Malformed or short requests and
write errors exit 1. Both QEMU modes passed byte and row checks through
the body limit and failure tests. The multipart form and program stage
under the local site directory. No browser or server ran.

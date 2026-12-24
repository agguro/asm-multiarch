# HTTP loopback request

The [x86 subtree example](../../../../x86_64/examples/networking/httpsocket/README.md)
uses a nested PHP path and four trailing line feeds. Keep the historical
user-agent bytes for exact fixture comparison. This client uses plain HTTP.

Run `make` and `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/httpsocket PORT`
only with a disposable listener on 127.0.0.1, port 1024 through 65535.
The [socket helpers](../../../lib/networking/README.md) send one request.
The [stream loop](../../../include/networking/stream_client.inc) prints
connection messages around the exact response using a 10,240-byte
static buffer. Close the peer after replying. Errors exit with status one.

`make -j4 test-all` passed release and DWARF tests under QEMU including
the exact request, binary responses across block boundaries, empty
response, bad arguments and refusal. Host Callgrind profiling is omitted.

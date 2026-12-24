# Exchange messages through a System V queue

These [Beej examples](http://beej.us/guide/bgipc/output/html/multipage/mq.html)
follow the [subtree and staging peers](../../../../x86_64/examples/ipc/queues/README.md).
Both use [ipc_key](../../../lib/ipc/README.md) with ./kirk and project B.
The sender creates an exclusive queue with permissions 0600. Both pass
only the text length to the kernel, excluding the eight-byte message type.

Use `make test-all` for bounded release and DWARF tests of both Armv8-A
PIEs in private directories. QEMU user tests matched libc ftok and passed
exclusive creation, collision refusal, blank and binary messages, 199 and
200 bytes, rejection of 201 bytes and verified removal after EOF and error.

For manual use, build with `make` and use a private empty directory with
a disposable file named kirk. Start build/release/kirk/kirk by absolute
path with QEMU and the sysroot. Only after successful creation, launch
build/release/spock/spock in the same directory. Wait for each quoted
reply before sending EOF. The sender removes the queue including unread
messages. Forced termination can leave it behind. Keys can collide, so
use only trusted peers and the isolated test fixture.

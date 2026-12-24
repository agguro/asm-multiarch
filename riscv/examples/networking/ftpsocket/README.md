# FTP control dialogue

`make test-all` checks both builds with a disposable loopback listener.
For manual
use run `timeout 5 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/ftpsocket PORT` against a synthetic
fixture on 127.0.0.1. Use the included test as the reply specification.

The basics subtree and staging programs send CWD before USER and PASS,
then SYST, PASV, PWD, CWD, PWD and QUIT. The local fixture rejects
the first CWD and the command sequence continues as originally written.
Fixed dummy strings replace the historical placeholders. The example
displays replies, with no attempt to interpret passive addresses, open
a data connection or transfer files. LIST was defined but never sent.

The length-prefixed command table keeps that sequence and uses CRLF.
Each reply is a single line of at most 256 bytes including LF. Tests
cover split writes, an exact-size greeting, premature EOF and a full
buffer without LF. No live accounts or services are used.
Both builds passed the [x86 fixtures](../../../../x86_64/examples/networking/ftpsocket/README.md) under QEMU.

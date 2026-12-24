# OpenSSL BIO client

[main.s](main.s) follows the [x86 implementation](../../../../x86_64/examples/networking/sslsocket/README.md)
and the NASM networking/sslsocket archive. The archived author credits
an unidentified C example. The port retains the 1,024-byte BIO reads
and checks for a peer shutdown notification before accepting the file.

## Real client

`make system` links the client only against target OpenSSL 3 and its
dependencies. Supply a target SYSROOT containing libssl.so.3 and
libcrypto.so.3 under lib. Run `make system-test` and
`make BUILD_MODE=debug system-test` with QEMU and host openssl.
The [TLS suite](test.py) creates temporary keys and certificates
for loopback trust, identity, truncation and file handling tests.
The target libraries were missing at link time. TLS remains untested.

For manual use, work in a private temporary directory with fixture.pem
as the local trust anchor. Invoke the absolute path to
build/release/default/sslsocket through qemu-riscv64 with the target
loader prefix and a disposable loopback port. Bound execution with
timeout. The listener must present a certificate for localhost and
close TLS after its reply. The client creates response.txt exclusively
with mode 0600 and removes partial output on detected read failures.

## Offline checks

`make -j4 test-all` builds bio_fixture, a separate executable using
[offline test doubles](fixture.s). It uses stdin and stdout and never
connects. Both modes passed seven cases covering invalid ports, simulated
connection failure, short writes, 4,099 binary bytes, read failure,
missing shutdown indication, exclusive creation and cleanup. This
provides no evidence of a TLS handshake or certificate verification.

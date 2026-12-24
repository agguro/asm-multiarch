# OpenSSL BIO client

`make test-all` builds release and DWARF PIE clients and runs a Python TLS
listener on loopback. The openssl CLI creates disposable fixture keys and
certificates inside the temporary test directory. The cases cover missing
trust input, a wrong name, an untrusted same-name certificate, abrupt
closure, a multi-block binary reply and an existing destination.

To use the demo manually, place the disposable listener's trust anchor in
fixture.pem in a new private directory and run
`timeout 5 build/release/sslsocket PORT` using the executable's absolute
path from there. The peer must present a certificate for localhost,
accept a GET for / and close TLS after sending its response. The program
connects only to 127.0.0.1 and creates response.txt exclusively with mode
0600. It removes its partial output on a detected read failure.

The archived author described an unidentified C example as the source.
The archive and SSL/socket subtree version, review and
staging forms all use BIO_new_ssl_connect, BIO_ctrl, BIO_write and
1024-byte BIO_read calls. The maintained build links OpenSSL 3 directly,
checks the peer against the fixture, handles partial writes and cleans up
the BIO chain and context. No public connection or system trust change
is needed.

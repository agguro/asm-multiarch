# Forking HTTP demonstration

Agguro's v0.1 example, inspired by asmutils-0.18 httpd, includes the
4/11/2014 socket correction. Licensed under the GNU General Public License
version 2. Run with `-v` or `-version` for credit and license details.

Build with `make`. Run `timeout 10 qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/archive/httpserver 4444`
and point a local example client at port 4444. The listener binds only
127.0.0.1. It serves one connection by default. Append `loop` for the
historical accept loop. Each child prints one read of up to 1024 bytes
and sends a fixed form with dummy cookies. Use synthetic input only.
No request parser, CGI execution or file serving is provided.

The archive, review, HTTP subtree and staging page submit to /.
`make CONFIG=basics` selects the subtree's /?t=1 form and earlier cookie
headers. Relative actions follow the selected port. Both use CRLF and
compute the length without a trailing NUL. Bind retries are bounded,
idle children time out and ppoll lets the parent periodically reap all
completed children with nonblocking wait4.

`make variants` tests both modes and forms, POST logging, an idle peer
alongside a second request, child cleanup, version and bind failure.

The [x86 implementation](../../../../x86_64/examples/networking/httpserver/README.md)
uses fork. RISC-V 64 clone with SIGCHLD and separate address spaces
gives each process its own copy of the poll record. Each wait resets
the ppoll timeout. All four builds passed under QEMU including concurrent
peers and verification that the parent reaped its children.

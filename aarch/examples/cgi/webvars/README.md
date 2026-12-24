# Display a synthetic CGI environment

Use only synthetic environments. Every entry is printed, including any
credentials supplied by a launcher. Never deploy this on a live server.

G. Adam Stanislav's [2000 example](../../../../nasm-archive/examples/common-gateway-interface/webvars.asm)
and Agguro's 64-bit update locate envp on the initial stack. The review,
staging and tui/cgi variants use spans. The basics page splits on the
first equals sign and marks empty values undefined. This Armv8-A port
preserves the [x86_64 changes](../../../../x86_64/examples/cgi/webvars/)
for bounds and HTML escaping. See [LICENSE](LICENSE) for redistribution.

With [the cross tools](../../../README.md), use the following commands.

```sh
make
env -i DEMO='a=b' qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/archive/webvars
make CONFIG=basics
env -i DEMO='a=b' qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/basics/webvars
make variants
make pristine
```

QEMU user 7.2 reordered variables and folded duplicate keys. Tests pass
empty and single-entry environments directly. A [test entry](raw.s)
places the other vectors on the guest stack before entering the same
program. Both variants passed six synthetic cases and failed stdout
in both modes. Each local site includes the license, GET client and
program. No server, browser or native Callgrind session ran.

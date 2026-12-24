# CGI working directory

The [NASM example](../../../../nasm-archive/examples/common-gateway-interface/cgiroot.asm)
reports the process directory. This depends on the launcher. It may
differ from the configured server root. Like the review, staging and
subtree versions, [cwd_acquire](../../../include/linux/cwd.inc) grows
the buffer by 16 bytes. The [maintained version](../../../../x86_64/examples/cgi/cgiroot/)
retries only ERANGE. The process must have exclusive ownership of brk.

Use [the RV64GC tools](../../../README.md) with `make` and run
`qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/cgiroot`
in a trusted synthetic directory. Expect a text/html header and the
directory including its final NUL via [write_span](../../../lib/io/README.md).
On lookup failure the response contains the original error body and a
diagnostic goes to stderr.

`make test-all` passed both modes under QEMU including long and removed
paths and failed writes. `make install` stages the executable and the
dependency-free HTML client under build/release/default/site. No browser
or server was started. Use `make again` to rebuild or `make pristine`
to clean. The optional Callgrind target requires native RISC-V 64 and
was unrun on this x86_64 host.

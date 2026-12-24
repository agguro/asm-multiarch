# unzip_docx_hack utility launcher

The child runs unzip testdoc.docx -d testdoc.docx-unzip. Use a fresh
output directory. The test extracts a synthetic word/document.xml.

The [original NASM program](../../../../x86_64/examples/tui/basics/compressing/unzip_docx_hack/)
and staging conversion use the same fixed arguments.
The [maintained version](../../../../x86_64/examples/compression/unzip_docx_hack/README.md)
checks child status. Armv8-A Linux uses clone with SIGCHLD for fork.
[wait_child](../../../lib/ipc/README.md) uses selector -1 for any child.
The parent returns the utility status, 128 plus signal or 1 for a process
error. Failed execve returns 127. No input arguments are required.

Use [the cross tools](../../../README.md) with `make` or `make debug`.
Only in a disposable directory with trusted synthetic inputs, run
`qemu-aarch64 -L /usr/aarch64-linux-gnu /absolute/path/to/build/release/default/unzip_docx_hack`.
Use `make test-all` for isolated tests or `make clean` to remove builds.

Both QEMU modes passed argument, empty environment, wait selector and
injected clone failure checks with host strace. The child executed the
host Info-ZIP unzip. Missing, malformed and valid inputs were checked.

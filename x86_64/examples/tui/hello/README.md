# Hello world with direct syscalls

Run make and ./build/release/hello. Expect "Hello world!" and one newline,
no input, exit 0. A short or failed write exits 1. This deliberately shows
both syscalls directly, without a helper, CRT or external libraries.

The NASM basic example, review and staged versions and original GNU-as
subtree program have the same message and behavior on success. Kept the
RIP-relative load, read-only message and explicit length. The archive's
elf64 DWARF build and subtree listing option are available as make debug
and make listing. Other targets: release, check, smoke, test, test-all,
size, disasm and clean. Both native PIE builds passed exact stdout and
a read-only stdout error case via the shared greeting test.

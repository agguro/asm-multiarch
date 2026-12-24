# Display environment values

Use an isolated environment. Without names this program prints every
entry in guest envp order, potentially including sensitive values.

    make
    env -i SAMPLE=green qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/subtree/printenv SAMPLE
    make VARIANT=archive
    env -i SAMPLE=green qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/archive/printenv --null SAMPLE

The first prints green plus LF, the second green plus NUL. Options
include -0, --null, --help, --version and -- before names beginning
with a dash. Missing names set status 1 while subsequent lookups
continue. Invalid options and output failures exit 2. Success exits 0.

The archive variant follows nasm-archive/examples/basics/printenv.asm
with a byte scan and individual writes. It retains the historical
version text crediting David MacKenzie and Richard Mlynarik, Copyright
(C) 2011 Free Software Foundation, Inc., GPLv3 or later, and the NASM
version by Agguro. The [subtree version](../../../../x86_64/examples/tui/printenv/README.md)
uses strlen and print_stringz and identifies the RISC-V 64 target.

`make variants` runs 17 cases per selection in both modes. Every
launch uses a replacement environment. QEMU user 7.2 presented the
test entries in reverse host insertion order on this system.

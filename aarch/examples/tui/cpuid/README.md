# Linux AArch64 processor identification

Use `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu -cpu cortex-a53 build/release/subtree/cpuid`.
The historical name follows nasm-archive/examples/basics/cpuid.asm
and the [x86_64 vendor example](../../../../x86_64/examples/tui/cpuid/README.md).
The RFLAGS ID toggle and CPUID vendor string are x86-specific.
This port finds AT_HWCAP on the Linux entry stack, checks HWCAP_CPUID
and only then reads MIDR_EL1. Bits 31–24 give the implementer byte.
Under emulation this describes the selected guest model.

The subtree tests a mask directly and prints three spans. With
`make VARIANT=archive` the shift-and-mask version patches two digits
into one writable message. An unavailable capability or failed write
exits 1. `make variants` checks both builds in release and DWARF,
including stripped copies, Cortex-A53 (0x41), A64FX (0x46), a fixture
that clears the feature bit and a failed output descriptor.

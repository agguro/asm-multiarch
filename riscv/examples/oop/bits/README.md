# Two independent bits

Agguro's NASM projects/OOP/Bits demonstration and [x86 consumer](../../../../x86_64/examples/oop/bits/README.md)
exercise two instances of the [bit class](../../../lib/oop/README.md).
Each change triggers its change callback before its state callback.
Repeating a value sends only the state notification. Get stays silent.
The example checks the change flag in a1 after each mutation and a0 after Get.
A failed check or write exits with status one.

Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/bits`.
The loader fixes up ten writable method pointers before execution.
The original event names select one of two messages by object identity.
`make again` rebuilds objects and listings. `make -j4 test-all`
verified all 17 notifications and failed output via /dev/full in
stripped release and DWARF builds.

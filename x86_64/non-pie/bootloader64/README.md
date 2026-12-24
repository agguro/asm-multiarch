# Direct BIOS transition to long mode

The archive examples/system/bootloader64 and subtree examples/tui/system
copies match. This AT&T port follows the OSDev Entering Long Mode Directly
example credited in boot.s, Agguro's annotations and the review conversion.

`make` assembles an ELF64 intermediate containing both .code16 and .code64.
The raw link places the 512-byte sector at 0x7c00. The padded floppy is a
boot carrier with no filesystem dependency. A far jump normalizes CS.
The CPU test toggles EFLAGS.ID, restores it, checks the maximum extended
CPUID leaf and tests EDX bit 29 of leaf 0x80000001. Unsupported CPUs
receive a BIOS teletype error. Four frames at 0x9000 through 0xcfff map
the first 2 MiB via 512 writable pages. Interrupts stay masked with an
empty IDT, so faults can reset the machine. CR4, CR3, EFER and CR0 enable
long mode before the code-selector jump. The data descriptor is writable.
The example assumes BIOS VGA text mode, paints 80 by 25 cells at 0xb8000,
writes Hello World! and halts. Run only on a disposable virtual machine.

`make check` checks the image, jumps and GDT. `make test` also uses
Python 3 and libx86emu.so.3 to check every byte of the four frames after
prefilling them with garbage. In the guest copy the CPU check returns
success and HLT replaces the first instruction before PIC access.
A native Linux PIE probe executes screen.inc on a stack buffer and checks
all character and attribute bytes. Both tests passed. CPU detection,
privileged transition and the full boot remain unexecuted.

`make images` uses GNU binutils to wrap the floppy for El Torito emulation.
The ISO directory, catalog, checksum and embedded bytes passed `make check`.
`make mkisofs-image` and `make run` require mkisofs and qemu-system-x86_64
respectively (15-second QEMU deadline). Both were unavailable. Use
`make again`, `make dump`, `make tar` or `make clean` for rebuilding,
inspecting the floppy, packaging sources or removing local products.

# RISC-V 64 Linux reference

The original riscv subtree at 23d4f5d67 contained 45 tracked paths.
The Banana Pi F3 board examples and their historical products
have moved to asm-banana-pi-f3 and are integrated under
sbc/banana-pi-f3 in asm-linux-maintenance.

The historical include/unistd.inc remains in this repository.

The ESP32-C3 board examples have moved to asm-esp32-c3 and are
integrated under mcu/esp32-c3 in asm-linux-maintenance. The historical include defines bare syscall
names such as read. New code uses prefixed constants in include/linux.inc
to avoid collisions with imported symbols.

Use GNU cross-binutils 2.40 (riscv64-linux-gnu-) and QEMU user 7.2.22
with /usr/riscv64-linux-gnu. The loader /lib/ld-linux-riscv64-lp64d.so.1
and libc.so.6 both report RISC-V ELF64 RVC double-float ABI. The baseline
is little-endian RV64GC with -mabi=lp64d and a 16-byte aligned stack.
Linux ecall takes a7 and arguments a0–a5. Normal PIEs use -fPIC with
local PC-relative addresses and disable assembler and linker relaxation
so startup code never depends on a CRT-initialized gp. No optional vector
or specialized bit operations are implied by this baseline.

Join [sources.tsv](sources.tsv) to [historical paths](../x86_64/sources.tsv)
on baseline_group. The x86_reference column is relative to x86_64 at
23d4f5d67. Destinations are relative to riscv. See [the catalog](CATALOG.md)
and [progress ledger](../PROGRESS.tsv). A dash is an unassigned destination.

Run `make audit` to check the mapping and maintained Linux source style.
`make rebuild JOBS=4` cleans and runs the [reviewed tests](tools/tests.tsv)
one directory at a time. Use `make test` to retain local products.
QEMU user execution provides emulation only. No target GUI libraries
for GTK, X11 or GLib were found in the default sysroot.

## Historical non-PIE groups

Of 27 original groups, eleven have Linux adaptations. Three feed the
[sectionless ET_EXEC layouts](non-pie/elf64header/README.md), three
map to [fixed instruction examples](examples/system/README.md), three
to [memory operations](lib/memory/README.md) and two to [string lengths](lib/strings/README.md).
The latter eight can use PIE on RV64. The remaining sixteen depend on
x86 firmware. The MikeOS FAT12 path requires real-mode BIOS services,
the long-mode transition needs x86 descriptor tables and EFER, and
both El Torito collections target PC BIOS, VBE and segmented transfers.
See the individual NOT_APPLICABLE reasons in the root ledger. No board
firmware or device tests form part of this Linux port.

## Validation

The [ledger](../PROGRESS.tsv) records 298 implemented groups, 383
historical exclusions, the retired qmake generator and 16 PC firmware
exceptions. The remaining group is the owner-reserved active Bluetooth
inquiry. All inquiry implementation and testing remains with the owner.
The reviewed runner excludes it.

The 348 completed selection records include 282 functional QEMU user
records covering 269 groups. Selections may combine several build modes
or share one destination. Results are specific to the tested paths.
The 66 remaining records comprise 42 assembled selections awaiting
dependencies, 16 unavailable build dependencies and eight linked
integrations without runtime results. Those eight cover four radio
cases, the target Python consumer, two zip creation paths and graphical
xterm. See the ledger for the commands and prerequisites.

Target GTK, GObject, Xlib and Qt window tests could not run. Object
checks cover relocations and imported names where host exports are
available. Six GTK callback harnesses use synthetic events. Tests with
stand-ins for Xlib, databases, GLib, notifications and OpenSSL do not
establish system-library interaction. The OpenSSL tests cover offline
transfers and file handling only. The optional target C++ consumer also
lacks its compiler. No radio, native hardware or system emulation was used.

Vector routines require Linux HWCAP V and V 1.0. Tests use QEMU with
VLEN 128 and 256 where recorded. Counter examples using rdtime require
user access to the time CSR. Guarded buffers, stack and register checks,
shared consumers and callback tests supplement the mechanical audit.
See each catalog entry for specific ABI and test coverage.

# Agguro bootable CDs

The archive projects BootCDROM and boot-cdrom use the same BIOS loader.
Their startup.inc definitions agree on all physical addresses. The review
conversions share the original layouts. Select a variant with `make shell`
or `make pem1`, `make pem2`, `make pem3`. The default builds all four
under build/MODE/cd.iso using GNU as and ld, without mounting anything.

| Archive | Catalog | Kernel and payload |
| --- | --- | --- |
| BootCDROM | Agguro Bootable CD | SHELL.BIN sweeps banks 0 through 78 and draws attributed characters |
| boot-cdrom | Phoenix Technologies LTD | Welcome before and after the far call. PEM1 starts at bank 10. PEM2 and PEM3 test the stack and print distinct messages |

The PEM script ships all three programs and starts PEM1. The other
selectors change the kernel's requested name. The older top-level PEM
recipe without any payload is covered by the missing-file behavior.
The archive PEM1 segment moves use invalid colon syntax, corrected here.
The two graphics loops advance SI continuously, OR bit 2 into each
byte and write 13 lines of 1280 bytes at a displacement of 256 times
the bank. They restore bank zero. The shell's historical 8 by 8 pixel
attribute routine retains its 40-column wrap and tab handling. These
are video experiments, sensitive to VBE bank granularity and BIOS fonts.

iso.s emits a primary ISO 9660 directory, both path tables, boot record,
catalog and extents. catalog.s supplies a valid checksum for the Agguro
record and the original Phoenix checksum. It adds a default no-emulation
entry loading four 512-byte units at 0x7c00. The historical mkisofs step
would generate its own catalog. `make extended MODE=pem1` retains that
Rock Ridge/Joliet option. `make run MODE=shell` selects a disposable
Cirrus QEMU machine with a 15-second deadline. Neither mkisofs nor
system QEMU was available here. Never write these images to a device.

boot.s checks INT 13h extensions and the El Torito drive. read.inc uses
a 16-byte address packet for the descriptor, first root block and one
contiguous file with the exact ;1 suffix. It skips short names, bounds
directory records and rounds sizes up without adding an extra block
for exact multiples. The kernel occupies 0070:0000 below the boot image.
It requests VBE mode 107h, loads the selected program at 3000:0000,
switches to stack 7000:fffe and restores its own stack after LRET.
These are trusted small images with a single root block.

`make check` verifies layouts and file bytes. `make test` also requires
Python 3 and libx86emu.so.3. All four loader-to-kernel-to-program paths
passed in RAM with bios.s servicing interrupts. Checks cover six disk
transfers, strings, bank sequences, final VGA window writes and shell
pixel count. Missing kernel, missing shell and a malformed root also
passed. The shim uses a single VGA window and records BIOS calls.
It cannot verify physical graphics, real firmware or ISO boot selection.

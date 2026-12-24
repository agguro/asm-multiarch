# FAT12 BIOS boot and greeting

The identical archive examples/system/bootloader16 and subtree
examples/tui/system/bootloader16 supply the MikeOS loader (2006–2013,
based on E Dehling's loader) and Agguro kernel. The loader's original
doc/LICENSE.TXT reference is retained. See also nasm-review's GNU conversion.

Run `make -j test` with GNU binutils, Python 3 and libx86emu.so.3.
`make check` alone checks the flat image and writes a 16-bit disassembly.
The BIOS loads sector zero at physical 0x7c00 with DL holding the drive.
The loader uses DS=07c0, reads 14 root sectors at LBA 19 and nine FAT
sectors at LBA 1 into 07c0:0200, and decodes the packed even and odd
cluster numbers. It uses 18 sectors per track and two heads on drive
zero, querying INT 13h otherwise. Use a standard 1.44 MiB floppy geometry.
Three failed attempts, an invalid cluster or a chain exceeding 64 KiB
lead to a diagnostic, key wait and reboot. The kernel starts at 2000:0000,
prints through INT 10h and waits in a HLT loop. This is a fixed teaching
image with a trusted kernel. The chain determines the load length.

floppy.s lays out both FAT copies, the root and a single cluster directly
in build/floppy.bin. bios.s supplies only the test interrupts, never part
of the image. Ten guest RAM cases passed, including a fragmented chain
ending on an odd cluster, the final root slot, drive geometry, transient
and permanent read failures, missing file, cycle and invalid links.
The shim models the first 40 sectors. This does not verify physical firmware.

`make again`, `make dump`, `make tar` and `make clean` rebuild, inspect,
package sources and remove local products. `make images` uses GNU binutils
to wrap the floppy for El Torito emulation. The ISO directory, catalog,
checksum and embedded bytes passed `make check`. The external equivalent
`make mkisofs-image` and 15-second system QEMU `make run` require
mkisofs and qemu-system-i386 respectively. Both were unavailable.
No mounts or device writes are needed.

AS = as
LD = ld
DIR := build
IMAGE := bootloader16
.PHONY: all images check test dump tar run clean
.SECONDARY:
.DELETE_ON_ERROR:
all: $(DIR)/floppy.bin
$(DIR)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --32 -I $(DIR) --fatal-warnings -al=$(@:.o=.lst) -o $@ $<
$(DIR)/%.bin: $(DIR)/%.o
	$(LD) -m elf_i386 -Ttext=0 --oformat binary -o $@ $<
$(DIR)/floppy.o: $(DIR)/boot.bin $(DIR)/kernel.bin
dump: all
	od -Ax -tx1z $(DIR)/floppy.bin >$(DIR)/floppy.dump
tar: all
	tar -czf $(DIR)/bootloader16.tar.gz -C .. iso $(addprefix bootloader16/, $(wildcard *.s)) bootloader16/Makefile bootloader16/README.md bootloader16/test.py
clean:
	$(RM) -r $(DIR)
$(DIR)/bios.bin: $(DIR)/bios.o
	$(LD) -m elf_i386 -Ttext=0x600 --oformat binary -o $@ $<
check: all
	objdump -D -b binary -mi8086 $(DIR)/boot.bin >$(DIR)/boot.dis
	python3 -BE test.py --layout
test: check $(DIR)/bios.bin
	timeout 12 python3 -BE test.py
include ../iso/floppy.mk
run: images
	timeout 15 qemu-system-i386 -cdrom $(DIR)/bootloader16.iso -boot d -k nl-be -vga std -nic none -snapshot
.PHONY: again
again:
	$(MAKE) -B all

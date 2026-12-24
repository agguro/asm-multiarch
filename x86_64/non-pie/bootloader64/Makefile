AS = as
LD = ld
DIR := build
IMAGE := bootloader64
.PHONY: all images check test dump tar run clean
.SECONDARY:
.DELETE_ON_ERROR:
all: $(DIR)/floppy.bin
$(DIR)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 -I $(DIR) --fatal-warnings -al=$(@:.o=.lst) -o $@ $<
$(DIR)/%.bin: $(DIR)/%.o
	$(LD) -m elf_x86_64 -Ttext=0x7c00 --oformat binary -o $@ $<
dump: all
	od -Ax -tx1z $(DIR)/floppy.bin >$(DIR)/floppy.dump
tar: all
	tar -czf $(DIR)/bootloader64.tar.gz -C .. iso $(addprefix bootloader64/, $(wildcard *.s)) bootloader64/Makefile bootloader64/README.md bootloader64/test.py bootloader64/screen.inc
clean:
	$(RM) -r $(DIR)
include ../iso/floppy.mk
run: images
	timeout 15 qemu-system-x86_64 -cdrom $(DIR)/bootloader64.iso -boot d -k nl-be -vga std -nic none -snapshot
.PHONY: again
again:
	$(MAKE) -B all
$(DIR)/boot.o $(DIR)/probe.o: screen.inc
$(DIR)/floppy.bin: $(DIR)/boot.bin
	cp $< $@
	truncate -s 1474560 $@
$(DIR)/probe: $(DIR)/probe.o
	$(LD) -pie --no-dynamic-linker -o $@ $<
check: all
	objdump -D -b binary -mi8086 --adjust-vma=0x7c00 $(DIR)/boot.bin >$(DIR)/boot.dis
	python3 -BE test.py --layout
test: check $(DIR)/probe
	timeout 8 python3 -BE test.py

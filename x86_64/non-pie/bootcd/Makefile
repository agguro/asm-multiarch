AS = as
LD = ld
modes := shell pem1 pem2 pem3
.PHONY: all $(modes) check test clean run extended
.DELETE_ON_ERROR:
.SECONDARY:
all: $(modes)
$(modes): %: build/%/cd.iso
build/shell/%: private id = 0
build/pem1/%: private id = 1
build/pem2/%: private id = 2
build/pem3/%: private id = 3
build/%/boot.bin: origin = 0x7c00
origin = 0
define rules
build/$(1)/%.o: %.s Makefile read.inc print.inc
	@mkdir -p $$(@D)
	$$(AS) --32 --fatal-warnings --defsym pem=$$(id) -I $$(@D) -al=$$(@:.o=.lst) -o $$@ $$<
build/$(1)/%.bin: build/$(1)/%.o
	$$(LD) -m elf_i386 -Ttext=$$(origin) --oformat binary -o $$@ $$<
build/$(1)/cd.iso: build/$(1)/iso.bin
	cp $$< $$@
build/$(1)/iso.o: ../iso/volume.inc build/$(1)/boot.bin build/$(1)/kernel.bin build/$(1)/catalog.bin build/$(1)/payload.bin
endef
$(foreach mode,$(modes),$(eval $(call rules,$(mode))))
$(foreach mode,pem1 pem2 pem3,build/$(mode)/iso.o): $(foreach mode,pem1 pem2 pem3,build/$(mode)/payload.bin)
clean:
	$(RM) -r build
build/shell/bios.bin: origin = 0x2000
check: all
	python3 -BE test.py --layout
test: check build/shell/bios.bin
	timeout 30 python3 -BE test.py
MODE ?= shell
run: build/$(MODE)/cd.iso
	timeout 15 qemu-system-x86_64 -boot d -cdrom $< -vga cirrus -m 512 -nic none -snapshot
extended: build/$(MODE)/cd.iso
	mkdir -p build/$(MODE)/files
	cp build/$(MODE)/boot.bin build/$(MODE)/files/bootload.bin
	cp build/$(MODE)/kernel.bin build/$(MODE)/files/
	$(if $(filter shell,$(MODE)),cp build/shell/payload.bin build/shell/files/shell.bin,$(foreach n,1 2 3,cp build/pem$(n)/payload.bin build/$(MODE)/files/pem$(n).bin && )true)
	mkisofs -V $(if $(filter shell,$(MODE)),AGGURO,PEM1) -R -J -c bootcat.bin -b bootload.bin -no-emul-boot -boot-load-size 4 -o build/$(MODE)/extended.iso build/$(MODE)/files

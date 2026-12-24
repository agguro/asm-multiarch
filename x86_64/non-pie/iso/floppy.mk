# Both firmware examples use the same El Torito floppy carrier.
.PHONY: images mkisofs-image
images: $(DIR)/$(IMAGE).iso
$(DIR)/carrier.o: ../iso/floppy.s ../iso/volume.inc $(DIR)/floppy.bin
	$(AS) --32 --fatal-warnings -I $(DIR) -o $@ $<
$(DIR)/$(IMAGE).iso: $(DIR)/carrier.o
	$(LD) -m elf_i386 -Ttext=0 --oformat binary -o $@ $<
check: check-image
.PHONY: check-image
check-image: images
	python3 -BE ../iso/check.py $(DIR)/$(IMAGE).iso $(DIR)/floppy.bin
mkisofs-image: $(DIR)/floppy.bin
	mkdir -p $(DIR)/iso
	cp $< $(DIR)/iso/boot.flp
	mkisofs -quiet -V AGGURO -input-charset iso8859-1 -o $(DIR)/external.iso -b boot.flp $(DIR)/iso

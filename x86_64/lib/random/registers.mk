PROBE := $(ROOT)/tests/random/registers.s
$(DIR)/registers.o: $(PROBE) Makefile ../registers.mk
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
$(DIR)/registers: $(DIR)/registers.o $(LIB)
	$(LD) -pie --dynamic-linker /lib64/ld-linux-x86-64.so.2 -z text -z noexecstack -o $@ $^
.PHONY: abi
abi: $(DIR)/registers
	python3 $(ROOT)/tools/style.py $(PROBE)
	timeout 3 $(DIR)/registers
test smoke: abi

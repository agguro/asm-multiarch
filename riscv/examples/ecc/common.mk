ROOT := ../../..
VARIANT := $(CONFIG)
SOURCES := main.s $(ROUTINE).s write_span.s
INCLUDES := $(ROOT)/include/linux.inc ../common.mk
vpath probe.s ..
vpath %.s $(ROOT)/lib/ecc $(ROOT)/lib/io
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
include $(ROOT)/common/program.mk
.PHONY: test test-all variants smoke callgrind
$(OUT)/probe: $(OUT)/probe.o $(OUT)/$(ROUTINE).o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
smoke: check
	$(RUN) $(BIN)
test: check $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/probe
	PYTHONPATH=.. python3 -B test.py $(QEMU) $(SYSROOT) $(BIN) $(CONFIG)
test-all variants:
	@set -e; for config in $(CONFIGS); do \
	    $(MAKE) CONFIG=$$config BUILD_MODE=release test; \
	    $(MAKE) CONFIG=$$config BUILD_MODE=debug test; \
	done
callgrind: debug
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --callgrind-out-file=build/debug/$(CONFIG)/callgrind.out.%p build/debug/$(CONFIG)/$(PROGRAM)

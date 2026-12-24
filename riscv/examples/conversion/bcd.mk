ROOT := ../../..
SOURCES := main.s convert.s nlz_bisect.s write_span.s
INCLUDES := ../bcd.mk $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath %.s .. $(ROOT)/lib/math $(ROOT)/lib/io
include $(ROOT)/common/program.mk
$(OUT)/probe: $(OUT)/probe.o $(OUT)/convert.o $(OUT)/nlz_bisect.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: test smoke test-all profile
test smoke: check $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/probe
	python3 -BE ../bcd_test.py $(BIN) $(QEMU) $(SYSROOT) $(CROSS)nm
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
profile: debug
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=build/debug/callgrind.out.%p build/debug/default/$(PROGRAM)

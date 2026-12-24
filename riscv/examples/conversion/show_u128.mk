SOURCES := main.s write_span.s
INCLUDES := ../preserve.inc ../show_u128.mk ../show_u128.inc $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath write_span.s $(ROOT)/lib/io
include $(ROOT)/common/program.mk
$(OUT)/caller.o: main.s $(INCLUDES) Makefile
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include $(MODE_FLAGS) --defsym PROBE=1 -o $@ $<
$(OUT)/probe: $(OUT)/caller.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: test smoke test-all profile
test smoke: check $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/probe
	python3 -BE ../show_u128.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
profile: debug
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=build/debug/callgrind.out.%p build/debug/default/$(PROGRAM)

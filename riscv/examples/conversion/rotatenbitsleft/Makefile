ROOT := ../../..
PROGRAM := rotatenbitsleft
SOURCES := main.s rotate.s josephus.s nlz_bisect.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath probe.s ..
vpath %.s $(ROOT)/lib/math $(ROOT)/lib/io
DEFINES = -al=$(@:.o=.lst)
include $(ROOT)/common/program.mk
.PHONY: pristine test smoke test-all
pristine: clean
smoke: check
	$(RUN) $(BIN)
test: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN) $(CROSS)nm
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
$(OUT)/probe: $(OUT)/probe.o $(OUT)/rotate.o $(OUT)/josephus.o $(OUT)/nlz_bisect.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
test: $(OUT)/probe
.PHONY: profile
profile: debug
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=build/debug/callgrind.out.%p build/debug/default/$(PROGRAM)

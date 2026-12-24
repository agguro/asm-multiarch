ROOT := ../../..
PROGRAM := minmax
SOURCES := main.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all
$(OUT)/probe: $(OUT)/probe.o $(OUT)/main.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -e probe -o $@ $^
test smoke: check $(OUT)/probe
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test

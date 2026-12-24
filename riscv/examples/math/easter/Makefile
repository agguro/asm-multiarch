ROOT := ../../..
PROGRAM := easter
SOURCES := main.s write_span.s
vpath write_span.s $(ROOT)/lib/io
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all
test smoke: check
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test

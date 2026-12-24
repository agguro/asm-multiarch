ROOT := ../../..
PROGRAM := josephus
SOURCES := main.s josephus.s nlz_bisect.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/math $(ROOT)/lib/io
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

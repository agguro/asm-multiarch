ROOT := ../../..
SOURCES := main.s wait_child.s write_span.s
INCLUDES := ../launch.inc ../archive.mk $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath %.s $(ROOT)/lib/ipc $(ROOT)/lib/io
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all
test smoke: check
	timeout 20 python3 -BE ../test.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test

ROOT := ../../..
CONFIG ?= native
VARIANT := $(CONFIG)
SOURCES := main.s write_span.s
vpath write_span.s $(ROOT)/lib/io
INCLUDES := ../gpm.inc ../gpm.mk $(EXTRA) $(ROOT)/include/linux.inc $(ROOT)/include/linux/file.inc $(ROOT)/include/networking/socket.inc
ifeq ($(CONFIG),legacy)
DEFINES := --defsym legacy=1
else ifneq ($(CONFIG),native)
$(error CONFIG must be legacy or native)
endif
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants
test smoke: check
	timeout 12 python3 -BE ../test.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	$(MAKE) CONFIG=legacy BUILD_MODE=release test
	$(MAKE) CONFIG=legacy BUILD_MODE=debug test
	$(MAKE) CONFIG=native BUILD_MODE=release test
	$(MAKE) CONFIG=native BUILD_MODE=debug test

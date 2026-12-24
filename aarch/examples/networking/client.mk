ROOT := ../../..
SOURCES := main.s local.s write_span.s
vpath local.s $(ROOT)/lib/networking
vpath write_span.s $(ROOT)/lib/io
INCLUDES := $(ROOT)/include/linux.inc $(ROOT)/include/linux/file.inc $(ROOT)/include/networking/socket.inc ../../networking/client.mk $(HEADERS)
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
TESTER ?= ../client_test.py
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all
test smoke: check
	timeout 20 python3 -BE $(TESTER) $(BIN) $(QEMU) $(SYSROOT)
TEST_CONFIGS ?= default
test-all:
	@set -e; for config in $(TEST_CONFIGS); do \
	    $(MAKE) CONFIG=$$config BUILD_MODE=release test; \
	    $(MAKE) CONFIG=$$config BUILD_MODE=debug test; \
	done

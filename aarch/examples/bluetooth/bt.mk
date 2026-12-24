ROOT := ../../..
CONFIG ?= fixture
override VARIANT := $(CONFIG)
SOURCES := main.s address.s write_span.s $(EXTRA)
INCLUDES := ../bt.mk $(HEADERS) $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/bluetooth $(ROOT)/lib/io
ifeq ($(CONFIG),radio)
override DEFINES := --defsym RADIO=1
else ifeq ($(CONFIG),fixture)
override DEFINES :=
else
$(error CONFIG must be fixture or radio)
endif
include $(ROOT)/common/program.mk

.PHONY: test smoke test-all variants
ifeq ($(CONFIG),fixture)
test smoke: check
	timeout 20 python3 -BE $(TEST) $(BIN) $(QEMU) $(SYSROOT)
else
test smoke:
	@echo "Radio execution excluded" >&2
	@exit 1
endif
test-all variants:
	$(MAKE) CONFIG=fixture BUILD_MODE=release test
	$(MAKE) CONFIG=fixture BUILD_MODE=debug test
	$(MAKE) CONFIG=radio BUILD_MODE=release check
	$(MAKE) CONFIG=radio BUILD_MODE=debug check

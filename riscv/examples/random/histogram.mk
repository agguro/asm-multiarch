ROOT := ../../..
CONFIG ?= counter
VARIANT := $(CONFIG)
SOURCES := main.s write_span.s
INCLUDES := ../histogram.mk ../histogram.inc $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
vpath write_span.s $(ROOT)/lib/io
ifeq ($(CONFIG),fixture)
OPTIONS := --defsym fixture=1
else ifneq ($(CONFIG),counter)
$(error CONFIG must be counter or fixture)
endif
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants
test smoke: check
	python3 -BE ../histogram.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	$(MAKE) CONFIG=counter BUILD_MODE=release test
	$(MAKE) CONFIG=counter BUILD_MODE=debug test
	$(MAKE) CONFIG=fixture BUILD_MODE=release test
	$(MAKE) CONFIG=fixture BUILD_MODE=debug test

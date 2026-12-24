ROOT := ../../..
PROGRAM := arguments
CONFIG ?= subtree
VARIANT := $(CONFIG)
SOURCES := main.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
ifeq ($(CONFIG),archive)
OPTIONS := --defsym archive=1
else ifeq ($(CONFIG),subtree)
SOURCES += print_stringz.s strlen.s u64toa.s
else
$(error select archive or subtree)
endif
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/strings $(ROOT)/lib/conversion
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants
test smoke: check
	python3 -BE test.py $(BIN) $(CONFIG) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for config in subtree archive; do \
	    $(MAKE) CONFIG=$$config BUILD_MODE=release test; \
	    $(MAKE) CONFIG=$$config BUILD_MODE=debug test; \
	done

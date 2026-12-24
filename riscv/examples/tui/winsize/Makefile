ROOT := ../../..
PROGRAM := winsize
VARIANT ?= subtree
SOURCES := main.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/strings $(ROOT)/lib/conversion
ifeq ($(VARIANT),subtree)
SOURCES += print_stringz.s strlen.s u64toa.s
else ifeq ($(VARIANT),archive)
DEFINES := --defsym ARCHIVE=1
else
$(error select subtree or archive)
endif
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants
test smoke: check
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
variants test-all:
	@set -e; for v in subtree archive; do for mode in release debug; do \
	  $(MAKE) VARIANT=$$v BUILD_MODE=$$mode test; done; done

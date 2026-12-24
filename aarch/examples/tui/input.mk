ROOT := ../../..
VARIANT ?= subtree
SOURCES := main.s write_span.s $(EXTRA_SOURCES)
INCLUDES := $(ROOT)/include/linux.inc ../input.mk $(EXTRA_INCLUDES)
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/ipc
ifeq ($(VARIANT),subtree)
ARCHIVE := 0
else ifeq ($(VARIANT),archive)
ARCHIVE := 1
else
$(error select subtree or archive)
endif
DEFINES = --defsym ARCHIVE=$(ARCHIVE) -al=$(@:.o=.lst)
include $(ROOT)/common/program.mk
TEST_SCRIPT ?= test.py
.PHONY: test smoke test-all variants
test smoke: check
	timeout 15 python3 -BE $(TEST_SCRIPT) $(BIN) $(VARIANT) $(QEMU) $(SYSROOT)
variants test-all:
	@set -e; for v in subtree archive; do for mode in release debug; do \
	  $(MAKE) VARIANT=$$v BUILD_MODE=$$mode test; done; done
	$(MAKE) VARIANT=subtree BUILD_MODE=release test

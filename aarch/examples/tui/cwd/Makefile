ROOT := ../../..
PROGRAM := cwd
VARIANT ?= subtree
INCLUDES := $(ROOT)/include/linux.inc $(ROOT)/include/linux/cwd.inc
SOURCES := main.s write_span.s
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/strings
ifeq ($(VARIANT),subtree)
SOURCES += strlen.s
DEFINES := --defsym ARCHIVE=0
else ifeq ($(VARIANT),archive)
DEFINES := --defsym ARCHIVE=1
else
$(error VARIANT must be subtree or archive)
endif
include $(ROOT)/common/program.mk
.PHONY: variants test-all test smoke
test smoke: check
	python3 -BE test.py $(BIN) $(VARIANT) $(QEMU) $(SYSROOT)
variants test-all:
	$(MAKE) VARIANT=subtree BUILD_MODE=release test
	$(MAKE) VARIANT=subtree BUILD_MODE=debug test
	$(MAKE) VARIANT=archive BUILD_MODE=release test
	$(MAKE) VARIANT=archive BUILD_MODE=debug test
	$(MAKE) VARIANT=subtree BUILD_MODE=release test

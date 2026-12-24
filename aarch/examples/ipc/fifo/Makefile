QEMU ?= qemu-aarch64
SYSROOT ?= /usr/aarch64-linux-gnu
ifeq ($(PROGRAM),)
BUILD_MODE ?= release
.PHONY: all pair speak tick check smoke test release debug test-all size disasm clean
all check pair: speak tick
speak tick:
	+$(MAKE) PROGRAM=$@ BUILD_MODE=$(BUILD_MODE) check
release debug:
	+$(MAKE) BUILD_MODE=$@ pair
test smoke: pair
	timeout 12 python3 -BE test.py build/$(BUILD_MODE) $(QEMU) $(SYSROOT)
test-all:
	+$(MAKE) BUILD_MODE=release test
	+$(MAKE) BUILD_MODE=debug test
size disasm:
	+$(MAKE) PROGRAM=speak $@
	+$(MAKE) PROGRAM=tick $@
clean:
	$(RM) -r build
else
ROOT := ../../..
SOURCES := main.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/io
VARIANT := $(PROGRAM)
include $(ROOT)/common/program.mk
ifeq ($(PROGRAM),speak)
OPTIONS := --defsym speaker=1
else ifneq ($(PROGRAM),tick)
$(error PROGRAM must be speak or tick)
endif
DEFINES = $(OPTIONS) -al=$(@:.o=.lst)
endif

QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
ifeq ($(PROGRAM),)
BUILD_MODE ?= release
.PHONY: all pair semdemo semrm check smoke test release debug test-all size disasm clean
all check pair: semdemo semrm
semdemo semrm:
	+$(MAKE) PROGRAM=$@ BUILD_MODE=$(BUILD_MODE) check
release debug:
	+$(MAKE) BUILD_MODE=$@ pair
test smoke: pair
	timeout 12 python3 -BE test.py build/$(BUILD_MODE) $(QEMU) $(SYSROOT)
test-all:
	+$(MAKE) BUILD_MODE=release test
	+$(MAKE) BUILD_MODE=debug test
size disasm:
	+$(MAKE) PROGRAM=semdemo $@
	+$(MAKE) PROGRAM=semrm $@
clean:
	$(RM) -r build
else
ROOT := ../../..
SOURCES := main.s write_span.s ipc_key.s read_exact.s
SOURCES += $(if $(filter semdemo,$(PROGRAM)),install_signal.s)
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/ipc
VARIANT := $(PROGRAM)
include $(ROOT)/common/program.mk
ifeq ($(PROGRAM),semdemo)
OPTIONS := --defsym demo=1
else ifneq ($(PROGRAM),semrm)
$(error PROGRAM must be semdemo or semrm)
endif
DEFINES = $(OPTIONS) -al=$(@:.o=.lst)
endif

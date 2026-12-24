ifeq ($(PROGRAM),)
MODE ?= release
.PHONY: all pair semdemo semrm check smoke test release debug test-all size disasm clean
all check pair: semdemo semrm
semdemo semrm:
	+$(MAKE) PROGRAM=$@ MODE=$(MODE) check
release debug:
	+$(MAKE) MODE=$@ pair
test smoke: pair
	timeout 12 python3 -E test.py build/$(MODE)
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
size disasm:
	+$(MAKE) PROGRAM=semdemo $@
	+$(MAKE) PROGRAM=semrm $@
clean:
	$(RM) -r build
else
ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/ipc/ipc_key.s $(ROOT)/lib/io/read_exact.s
CONFIG := $(PROGRAM)
SOURCES += $(if $(filter semdemo,$(PROGRAM)),$(ROOT)/lib/ipc/install_signal.s)
include $(ROOT)/common/pie.mk
ifeq ($(PROGRAM),semdemo)
AS_OPTIONS += --defsym demo=1
else ifneq ($(PROGRAM),semrm)
$(error PROGRAM must be semdemo or semrm)
endif
AS_OPTIONS += -al=$(@:.o=.lst)
endif

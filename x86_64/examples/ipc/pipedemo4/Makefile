PROGRAM := pipedemo4
CONFIG ?= vector
WAIT :=
SUPPORT = $(ROOT)/lib/ipc/decimal_line.s
include ../pipe.mk
ifeq ($(CONFIG),separate)
AS_OPTIONS += --defsym separate=1
else ifneq ($(CONFIG),vector)
$(error CONFIG must be vector or separate)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=vector test-all
	+$(MAKE) CONFIG=separate test-all

CONFIG ?= byte
PROGRAM := $(if $(filter byte,$(CONFIG)),checkparitybit,checkparity)
ROUTINES = $(ROOT)/lib/ecc/checkparity.s
include ../common.mk
ifeq ($(CONFIG),odd)
AS_OPTIONS += --defsym high_bit=1 --defsym odd=1
else ifeq ($(CONFIG),even)
AS_OPTIONS += --defsym high_bit=1
else ifneq ($(CONFIG),byte)
$(error CONFIG must be byte, even or odd)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=byte test-all
	+$(MAKE) CONFIG=even test-all
	+$(MAKE) CONFIG=odd test-all

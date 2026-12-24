PROGRAM := calculateparity
ROUTINES = $(ROOT)/lib/ecc/parity.s
include ../common.mk
ifeq ($(CONFIG),odd)
AS_OPTIONS += --defsym odd=1
endif
.PHONY: variants
variants:
	+$(MAKE) test-all
	+$(MAKE) CONFIG=odd test-all

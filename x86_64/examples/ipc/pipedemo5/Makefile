PROGRAM := pipedemo5
CONFIG ?= archive
include ../pipe.mk
ifeq ($(CONFIG),quoted)
AS_OPTIONS += --defsym quoted=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or quoted)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=quoted test-all

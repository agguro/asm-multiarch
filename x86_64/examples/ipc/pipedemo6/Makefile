PROGRAM := pipedemo6
CONFIG ?= archive
INCLUDES := ../pipe.inc $(CONFIG).inc
EXTRA = $(ROOT)/lib/io/read_exact.s
include ../fork.mk
ifeq ($(CONFIG),pipeline)
AS_OPTIONS += --defsym pipeline=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or pipeline)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=pipeline test-all

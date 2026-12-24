PROGRAM := pipedemo3
CONFIG ?= archive
INCLUDES := ../pipe.inc
include ../fork.mk
ifeq ($(CONFIG),counted)
AS_OPTIONS += --defsym counted=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or counted)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=counted test-all

PROGRAM := exeapp1
HELPER := hello
HELPER_SOURCE := ../hello
CONFIG ?= archive
include ../exec.mk
ifeq ($(CONFIG),named)
AS_OPTIONS += --defsym named=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or named)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=named test-all

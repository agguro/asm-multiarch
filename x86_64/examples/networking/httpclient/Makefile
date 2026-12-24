PROGRAM := httpclient
CONFIG ?= verbose
include ../client.mk
ifeq ($(CONFIG),quiet)
AS_OPTIONS += --defsym quiet=1
else ifneq ($(CONFIG),verbose)
$(error CONFIG must be verbose or quiet)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=verbose test-all
	+$(MAKE) CONFIG=quiet test-all

PROGRAM := sigfpe
CONFIG ?= archive
include ../signal.mk
ifeq ($(CONFIG),retry)
AS_OPTIONS += --defsym retry=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or retry)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=retry test-all

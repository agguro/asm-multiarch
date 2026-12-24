CONFIG ?= archive
ifeq ($(CONFIG),archive)
PROGRAM := cookies
else ifeq ($(CONFIG),basics)
PROGRAM := setcookie
else
$(error CONFIG must be archive or basics)
endif
CLIENT := $(PROGRAM).html
INCLUDES := ../fixed.inc
include ../common.mk
ifeq ($(CONFIG),basics)
AS_OPTIONS += --defsym basics=1
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=archive install
	+$(MAKE) CONFIG=basics test-all
	+$(MAKE) CONFIG=basics install

INCLUDES := ../table.inc ../table.mk
SUPPORT = environment.s $(EXTRA)
CONFIG ?= archive
override VARIANT := $(CONFIG)
MULTI_CONFIG := 1
ifeq ($(CONFIG),basics)
override PROGRAM := $(BASICS)
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
override CLIENT := $(PROGRAM).html
include ../common.mk
vpath strlen.s $(ROOT)/lib/strings
.PHONY: variants
variants: test-all
test-all:
	$(MAKE) CONFIG=archive selected-tests
	$(MAKE) CONFIG=basics selected-tests

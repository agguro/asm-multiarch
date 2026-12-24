CONFIG ?= archive
override VARIANT := $(CONFIG)
INCLUDES := ../fixed.inc ../fixed.mk
ifeq ($(CONFIG),basics)
DEFINES = --defsym BASICS=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
MULTI_CONFIG := 1
include ../common.mk
.PHONY: variants
variants: test-all
test-all:
	$(MAKE) CONFIG=archive selected-tests
	$(MAKE) CONFIG=basics selected-tests

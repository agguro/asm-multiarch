PROGRAM := webvars
CLIENT := webvars.html
INCLUDES := ../table.inc
CONFIG ?= archive
include ../common.mk
ifeq ($(CONFIG),basics)
AS_OPTIONS += --defsym basics=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
.PHONY: variants license
install: license
license:
	install -Dm644 LICENSE $(DIR)/site/LICENSE
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=archive install
	+$(MAKE) CONFIG=basics test-all
	+$(MAKE) CONFIG=basics install

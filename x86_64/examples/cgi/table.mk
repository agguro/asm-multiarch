INCLUDES := ../table.inc
SUPPORT = $(ROOT)/lib/cgi/environment.s $(EXTRA)
include ../common.mk
$(OBJECTS): ../table.mk
.PHONY: variants
variants:
	+$(MAKE) test-all
	+$(MAKE) install
	+$(MAKE) PROGRAM=$(BASICS) CONFIG=basics test-all
	+$(MAKE) PROGRAM=$(BASICS) CONFIG=basics install

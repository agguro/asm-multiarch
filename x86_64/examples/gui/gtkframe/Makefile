ROOT := ../../..
PROGRAM := gtkframe
FIRST ?= in
ifneq ($(FIRST),in)
ifneq ($(FIRST),none)
$(error FIRST must be in or none)
endif
endif
CONFIG := $(FIRST)
LOGO := yes
include $(ROOT)/common/gtk_window.mk
AS_OPTIONS += --defsym FIRST_SHADOW=$(if $(filter in,$(FIRST)),1,0)

.PHONY: variants
variants:
	+$(MAKE) FIRST=in test-all
	+$(MAKE) FIRST=none test-all
	+$(MAKE) FIRST=in test

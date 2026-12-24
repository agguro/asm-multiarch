PROGRAM := exeapp2
HELPER := arguments
HELPER_SOURCE := ../../tui/arguments
CONFIG ?= subtree
HELPER_OPTIONS = VARIANT=$(if $(filter archive,$(CONFIG)),archive,subtree)
include ../exec.mk
ifeq ($(CONFIG),staging)
AS_OPTIONS += --defsym staging=1
else ifneq ($(CONFIG),archive)
ifneq ($(CONFIG),subtree)
$(error CONFIG must be archive, subtree or staging)
endif
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=subtree test-all
	+$(MAKE) CONFIG=staging test-all

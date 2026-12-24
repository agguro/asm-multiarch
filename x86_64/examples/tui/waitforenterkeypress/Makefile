ROOT := ../../..
PROGRAM := waitforenterkeypress
VARIANT ?= subtree
ifneq ($(VARIANT),subtree)
ifneq ($(VARIANT),archive)
$(error VARIANT must be subtree or archive)
endif
endif
CONFIG := $(VARIANT)
SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/macros/key_wait.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += --defsym ARCHIVE=$(if $(filter archive,$(VARIANT)),1,0)

.PHONY: variants
variants:
	+$(MAKE) VARIANT=subtree test-all
	+$(MAKE) VARIANT=archive test-all
	+$(MAKE) VARIANT=subtree test
test smoke: check
	timeout 6 python3 -E $(ROOT)/tests/tui/key_wait.py $(BIN) $(VARIANT)

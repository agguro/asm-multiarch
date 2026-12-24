ROOT := ../../..
CONFIG ?= native
SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := ../gpm.inc $(EXTRA)
include $(ROOT)/common/pie.mk
$(OBJECTS): ../gpm.mk
ifeq ($(CONFIG),legacy)
AS_OPTIONS += --defsym legacy=1
else ifneq ($(CONFIG),native)
$(error CONFIG must be legacy or native)
endif
test smoke: check
	timeout 12 python3 -B -E ../test.py $(BIN)
.PHONY: variants
variants:
	+$(MAKE) CONFIG=legacy test-all
	+$(MAKE) CONFIG=native test-all

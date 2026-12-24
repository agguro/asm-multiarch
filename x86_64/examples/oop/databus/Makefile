ROOT := ../../..
PROGRAM := databus
SOURCES := main.s $(ROOT)/lib/oop/bit.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/oop/databus.inc $(ROOT)/include/oop/bit.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.list)
.PHONY: again
again:
	+$(MAKE) -B all
test smoke: check
	python3 test.py $(BIN)

ifeq ($(CONFIG),events)
AS_OPTIONS += --defsym all_events=1
endif
.PHONY: variants
variants:
	+$(MAKE) test-all
	+$(MAKE) CONFIG=events test-all

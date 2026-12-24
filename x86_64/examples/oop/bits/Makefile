ROOT := ../../..
PROGRAM := bits
SOURCES := main.s $(ROOT)/lib/oop/bit.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/oop/bit.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.list)
.PHONY: again
again:
	+$(MAKE) -B all
test smoke: check
	python3 test.py $(BIN)

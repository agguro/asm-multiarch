ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/networking/local.s $(ROOT)/lib/io/write_span.s $(SUPPORT)
INCLUDES := $(HEADERS)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../vat.mk
test smoke: check
	timeout 15 python3 -B -E ../vat_test.py $(BIN)
.PHONY: callgrind
callgrind: check
	timeout 25 python3 -B -E ../vat_test.py $(BIN) profile

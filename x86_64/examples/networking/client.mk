ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/networking/local.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/networking/stream_client.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../client.mk
test smoke: check
	timeout 12 python3 -B -E ../client_test.py $(BIN)
.PHONY: callgrind
callgrind: check
	timeout 15 python3 -B -E ../client_test.py $(BIN) profile

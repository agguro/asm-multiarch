PROGRAM := ftpsocket
ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/networking/local.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): Makefile
test smoke: check
	timeout 12 python3 -B -E test.py $(BIN)
.PHONY: callgrind
callgrind: check
	timeout 15 python3 -B -E test.py $(BIN) profile

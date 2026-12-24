ROOT := ../../..
PROGRAM := httpserver
CONFIG ?= archive
SOURCES := main.s $(ROOT)/lib/networking/local.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/ipc/wait_child.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(CONFIG),basics)
AS_OPTIONS += --defsym basics=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
test smoke: check
	timeout 12 python3 -B -E test.py $(BIN)
.PHONY: variants callgrind
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=basics test-all
callgrind: check
	timeout 15 python3 -B -E test.py $(BIN) profile

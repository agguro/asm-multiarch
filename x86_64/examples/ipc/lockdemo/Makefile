PROGRAM := lockdemo
CONFIG ?= staging
ROOT := ../../..
SOURCES = main.s $(ROOT)/lib/io/write_span.s $(EXTRA)
EXTRA = $(ROOT)/lib/io/read_exact.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
test smoke: check
	timeout 8 python3 -E test.py $(BIN)
ifeq ($(CONFIG),subtree)
AS_OPTIONS += --defsym subtree=1
else ifneq ($(CONFIG),staging)
$(error CONFIG must be staging or subtree)
endif
.PHONY: variants callgrind
variants:
	+$(MAKE) CONFIG=staging test-all
	+$(MAKE) CONFIG=subtree test-all
callgrind: check
	timeout 8 python3 -E test.py $(BIN) profile

ROOT := ../../..
PROGRAM := extxterm
CONFIG ?= start
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/ipc/wait_child.s
ifneq ($(CONFIG),start)
SOURCES += $(ROOT)/lib/system/start_main.s
endif
FIXED_LAYOUT := $(if $(filter fixed,$(CONFIG)),yes,no)
include $(ROOT)/common/pie.mk
ifneq ($(CONFIG),start)
AS_OPTIONS += --defsym use_main=1
endif
ifeq ($(CONFIG),fixed)
LD_OPTIONS = -no-pie -z noexecstack -z defs
.PHONY: fixed-check
check: fixed-check
fixed-check: all
	@! readelf -lW $(BIN) | grep -q INTERP
	@nm $(OBJECTS) | grep -q ' T main$$'
else
ifneq ($(CONFIG),start)
ifneq ($(CONFIG),main)
$(error CONFIG must be start, main or fixed)
endif
endif
endif
test smoke: check
	timeout 12 python3 -E test.py $(BIN)
.PHONY: variants pristine
pristine: clean
variants:
	+$(MAKE) CONFIG=start test-all
	+$(MAKE) CONFIG=main test-all
	+$(MAKE) CONFIG=fixed test-all

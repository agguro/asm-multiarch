ROOT := ../../..
PROGRAM := mt19937-64
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
CONFIG ?= array
SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := engine.inc array.inc
ifneq ($(filter timed fixture,$(CONFIG)),)
SOURCES += ../../math/decimal.s
INCLUDES += ../../math/timed.inc $(ROOT)/include/linux/time.inc ../mt_report.inc ../mt_decimal.inc
endif
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifneq ($(filter timed fixture,$(CONFIG)),)
AS_OPTIONS += --defsym wide=1 --defsym manual=1
ifeq ($(CONFIG),fixture)
AS_OPTIONS += --defsym fixture=1
endif
else ifeq ($(CONFIG),fallback)
AS_OPTIONS += --defsym fallback=1
else ifneq ($(CONFIG),array)
$(error select array, fallback, timed or fixture)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=array test-all
	+$(MAKE) CONFIG=fallback test-all
	+$(MAKE) CONFIG=timed test-all
	+$(MAKE) CONFIG=fixture test-all
test smoke: check
	timeout 20 python3 test.py $(BIN)

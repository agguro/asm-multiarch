ROOT := ../../..
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
FORMAT ?= string
SEED ?= clock
CONFIG := $(FORMAT)-$(SEED)
SOURCES := main.s ../../math/decimal.s $(ROOT)/lib/io/write_span.s
INCLUDES := ../../math/timed.inc $(ROOT)/include/linux/time.inc ../mt_decimal.inc ../mt_report.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(FORMAT),manual)
AS_OPTIONS += --defsym manual=1
else ifneq ($(FORMAT),string)
$(error FORMAT must be string or manual)
endif
ifeq ($(SEED),fixture)
AS_OPTIONS += --defsym fixture=1
else ifneq ($(SEED),clock)
$(error SEED must be clock or fixture)
endif
$(OBJECTS): ../mt.mk
.PHONY: variants callgrind
variants:
	+$(MAKE) FORMAT=string SEED=clock test-all
	+$(MAKE) FORMAT=manual SEED=clock test-all
	+$(MAKE) FORMAT=string SEED=fixture test-all
	+$(MAKE) FORMAT=manual SEED=fixture test-all
test smoke: check
	timeout 20 python3 test.py $(BIN)
callgrind: check
	timeout 45 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN) >/dev/null

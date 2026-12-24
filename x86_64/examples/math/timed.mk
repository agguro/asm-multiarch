SOURCES := main.s ../decimal.s $(ROOT)/lib/io/write_span.s
INCLUDES += ../timed.inc $(ROOT)/include/linux/time.inc
CONFIG := $(PROGRAM)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(PROGRAM),$(SHORT))
AS_OPTIONS += --defsym short_name=1
endif
$(OBJECTS): ../timed.mk
.PHONY: variants callgrind
variants:
	+$(MAKE) test-all
	+$(MAKE) PROGRAM=$(SHORT) test-all
test smoke: check
	python3 test.py $(BIN)
callgrind: check
	timeout 12 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN) $(PROFILE_ARGS)

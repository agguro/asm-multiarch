ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := ../histogram.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(CONFIG),fixture)
AS_OPTIONS += --defsym fixture=1
endif
.PHONY: variants callgrind
variants:
	+$(MAKE) test-all
	+$(MAKE) CONFIG=fixture test-all
$(OBJECTS): ../histogram.mk
test smoke: check
	python3 ../histogram.py $(BIN)
callgrind: check
	timeout 8 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN) >/dev/null

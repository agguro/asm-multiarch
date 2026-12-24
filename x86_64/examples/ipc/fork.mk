ROOT := ../../..
WAIT ?= $(ROOT)/lib/ipc/wait_child.s
SOURCES := main.s $(WAIT) $(ROOT)/lib/io/write_span.s $(EXTRA)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../fork.mk
test smoke: check
	timeout 12 python3 -B -E test.py $(BIN)
.PHONY: callgrind
callgrind: check
	timeout 12 valgrind --tool=callgrind --collect-jumps=yes --dump-instr=yes --callgrind-out-file=$(DIR)/callgrind.%p $(BIN) $(ARGS) </dev/null >/dev/null

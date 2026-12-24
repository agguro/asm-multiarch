ROOT := ../../..
PROGRAM := ip2hex
SOURCES := main.s $(ROOT)/lib/networking/ipv4.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
test smoke: check
	python3 test.py $(BIN)
.PHONY: callgrind
callgrind: check
	timeout 8 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN) 192.0.2.1

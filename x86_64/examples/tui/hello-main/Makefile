ROOT := ../../..
PROGRAM := hello-main
SOURCES := main.s $(ROOT)/lib/system/start_main.s $(ROOT)/lib/io/print.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk

test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py $(BIN) 'Hello world from main'

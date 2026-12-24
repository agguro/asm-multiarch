ROOT := ../../..
PROGRAM := easter
SOURCES := main.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
test smoke: check
	timeout 6 python3 -E test.py $(BIN)

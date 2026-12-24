ROOT := ../../..
PROGRAM := threads
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/strings/strlen.s
include $(ROOT)/common/pie.mk
test smoke: check
	timeout 12 python3 -E test.py $(BIN)

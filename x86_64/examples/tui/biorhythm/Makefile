ROOT := ../../..
PROGRAM := biorhythm
SOURCES := main.s $(ROOT)/lib/time/daysinmonth.s $(ROOT)/lib/time/leapyear.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk

test smoke: check
	timeout 12 python3 -E test.py $(BIN)

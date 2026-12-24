ROOT := ../../../..
PROGRAM := sleep
SOURCES := main.s $(ROOT)/lib/system/sleep.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/linux/time.inc
include $(ROOT)/common/pie.mk

test smoke: check
	timeout 9 python3 -E test.py $(BIN)
profile: debug
	timeout 20 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes \
	  --callgrind-out-file=build/debug/callgrind.out build/debug/sleep

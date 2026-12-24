ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := address
MODULES := $(OUT)/address.o
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)

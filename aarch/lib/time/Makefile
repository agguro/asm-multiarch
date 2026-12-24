ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := calendar
NAMES := daysinmonth leapyear quadrimester semester shiftedmonth trimester weekend
MODULES := $(addprefix $(OUT)/,$(addsuffix .o,$(NAMES)))
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)

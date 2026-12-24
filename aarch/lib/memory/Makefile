ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
MODULES := $(OUT)/memcpy.o $(OUT)/memmove.o $(OUT)/memset.o
LIBRARY := memory
include $(ROOT)/common/module.mk
test smoke: check
	timeout 30 $(QEMU) -L $(SYSROOT) $(BIN)

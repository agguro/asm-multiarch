ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
LIBRARY := ipc
MODULES := $(OUT)/wait_child.o $(OUT)/decimal_line.o $(OUT)/install_signal.o $(OUT)/ipc_key.o
include $(ROOT)/common/module.mk
test smoke: check
	$(RUN) $(BIN)
	python3 -BE key_test.py $(QEMU) $(SYSROOT) $(BIN)

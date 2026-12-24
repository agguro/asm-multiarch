ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
LIBRARY := cgi
MODULES := $(OUT)/environment.o $(OUT)/post.o
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)

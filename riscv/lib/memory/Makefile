ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
MODULES := $(OUT)/memcpy.o $(OUT)/memmove.o $(OUT)/memset.o
LIBRARY := memory
include $(ROOT)/common/module.mk
test smoke: check
	timeout 45 $(QEMU) -L $(SYSROOT) -cpu rv64,v=false $(BIN)
	@status=0; $(RUN) -cpu rv64,v=false $(BIN) vector || status=$$?; test $$status = 77
	timeout 60 $(QEMU) -L $(SYSROOT) -cpu rv64,v=true,vlen=128,vext_spec=v1.0 $(BIN) vector
	timeout 60 $(QEMU) -L $(SYSROOT) -cpu rv64,v=true,vlen=256,vext_spec=v1.0 $(BIN) vector

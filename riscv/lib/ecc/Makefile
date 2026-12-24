ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := libecc
MODULES := $(OUT)/parity.o $(OUT)/checkparity.o $(OUT)/hamming.o
include $(ROOT)/common/module.mk
$(OUT)/dynamic: $(OUT)/probe.o $(OUT)/write_span.o $(OUT)/libecc.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $(filter %.o,$^) -L$(OUT) -lecc
test smoke: check $(OUT)/dynamic
	$(CROSS)readelf -Wd $(OUT)/dynamic | grep -F '[libecc.so]'
	python3 -BE test.py $(QEMU) $(SYSROOT) $(OUT) $(CROSS)nm

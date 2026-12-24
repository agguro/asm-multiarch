ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc ../qt.mk
vpath write_span.s ../io
include $(ROOT)/common/program.mk
MODULES := $(OUT)/$(LIBRARY).o
include $(ROOT)/common/module.mk
$(OUT)/dynamic: $(OUT)/probe.o $(OUT)/write_span.o $(OUT)/$(LIBRARY).so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $(filter %.o,$^) -L$(OUT) -l:$(LIBRARY).so
test smoke: check $(OUT)/dynamic
	$(CROSS)readelf -Wd $(OUT)/dynamic | grep -F '[$(LIBRARY).so]'
	python3 -BE test.py $(QEMU) $(SYSROOT) $(OUT) $(CROSS)

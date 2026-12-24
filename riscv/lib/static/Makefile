ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
LIBRARY := static
MODULES := $(OUT)/static.o
include $(ROOT)/common/module.mk
all check: $(OUT)/libstatic.a $(OUT)/shared_probe
$(OUT)/libstatic.a: $(OUT)/static.a
	ln -sfn static.a $@
$(OUT)/shared_probe: $(OUT)/probe.o $(OUT)/static.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z defs -z text -z noexecstack -o $@ $< -L$(OUT) -l:static.so
test smoke: check
	$(CROSS)readelf -Wd $(OUT)/shared_probe | grep -F 'Shared library: [static.so]'
	python3 -BE test.py $(QEMU) $(SYSROOT) $(OUT)

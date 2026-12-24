ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := libmodulo97
MODULES := $(OUT)/libmodulo97.o
include $(ROOT)/common/module.mk

$(OUT)/dynamic: $(OBJECTS) $(OUT)/libmodulo97.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -rpath '$$ORIGIN' -o $@ $(OBJECTS) -L$(OUT) -lmodulo97
test smoke: check $(OUT)/dynamic
	$(CROSS)readelf -Wldr $(OUT)/dynamic > $(OUT)/dynamic.headers
	grep -q 'NEEDED.*libmodulo97.so' $(OUT)/dynamic.headers
	! grep -q TEXTREL $(OUT)/dynamic.headers
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN) $(OUT)/dynamic

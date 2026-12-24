ROOT := ../../..
PROGRAM := provider_probe
SOURCES := provider_probe.s write_span.s
vpath provider_probe.s ..
vpath write_span.s $(ROOT)/lib/io
INCLUDES := $(ROOT)/include/linux.inc ../provider.mk $(HEADERS)
VARIANT := $(CONFIG)
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
include $(ROOT)/common/program.mk
MODULES := $(OUT)/$(LIBRARY).o
include $(ROOT)/common/module.mk
$(OUT)/dynamic: $(OBJECTS) $(OUT)/$(LIBRARY).so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -rpath '$$ORIGIN' -o $@ $(OBJECTS) -L$(OUT) -l:$(LIBRARY).so
test smoke: check $(OUT)/dynamic
	$(CROSS)readelf -Wldr $(OUT)/dynamic > $(OUT)/dynamic.headers
	grep -q 'NEEDED.*$(LIBRARY).so' $(OUT)/dynamic.headers
	! grep -q TEXTREL $(OUT)/dynamic.headers
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN) $(OUT)/dynamic

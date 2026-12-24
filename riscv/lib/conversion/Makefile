ROOT := ../..
PROGRAM := format_test
SOURCES := format_test.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := conversion
MODULES := $(OUT)/u64toa.o $(OUT)/u64tohex.o $(OUT)/u64tobin.o $(OUT)/bin2bcd_big.o
MODULES_FIXED := bcd2ascii
MODULES_FIXED += bin2hexascii bin2hexascii_uint8 bin2hex_vectors
MODULES_FIXED += hex_legacy
MODULES_FIXED += bcd_x87
MODULES_FIXED += bcd_rotate
MODULES_FIXED += bin2bcd bin2bcd_lanes
MODULES_FIXED += bin2bcdU
MODULES_FIXED += bin2bcdP
MODULES_FIXED += bcd_reverse
MODULES_FIXED += $(addprefix bcd2bin_uint,4 8 16 32 64 128)
MODULES += $(addprefix $(OUT)/,$(addsuffix .o,$(MODULES_FIXED)))
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)
vpath read_exact.s ../io
$(OUT)/big_probe: $(OUT)/big_probe.o $(OUT)/write_span.o $(OUT)/read_exact.o $(OUT)/conversion.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: big-test
big-test: $(OUT)/big_probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
	python3 -BE big_test.py $(QEMU) $(SYSROOT) $<
test smoke: big-test
$(OUT)/conversion_probe.o: methods.inc
$(OUT)/conversion_probe: $(OUT)/conversion_probe.o $(OUT)/write_span.o $(OUT)/conversion.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: fixed-check fixed-test
fixed-check: $(OUT)/conversion_probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
fixed-test: fixed-check
	python3 -BE fixed_test.py $(QEMU) $(SYSROOT) $(OUT)/conversion_probe
test smoke: fixed-test

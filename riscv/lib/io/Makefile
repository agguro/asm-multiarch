ROOT := ../..
PROGRAM := output_test
SOURCES := output_test.s
INCLUDES := $(ROOT)/include/linux.inc
vpath strlen.s ../strings
vpath u64toa.s ../conversion
include $(ROOT)/common/program.mk
LIBRARY := io
MODULES := $(OUT)/write_span.o $(OUT)/print_stringz.o $(OUT)/strlen.o $(OUT)/read_exact.o $(OUT)/print.o $(OUT)/u64toa.o $(OUT)/print_uint8array.o $(OUT)/write_string_bytes.o
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)

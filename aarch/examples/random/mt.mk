ROOT := ../../..
SOURCES := main.s decimal.s write_span.s
vpath decimal.s $(ROOT)/lib/math
vpath write_span.s $(ROOT)/lib/io
INCLUDES := ../../math/timed.inc $(ROOT)/include/linux.inc ../mt_decimal.inc ../mt_report.inc ../mt.mk $(HEADERS)
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
include $(ROOT)/common/program.mk
ifeq ($(BUILD_MODE),release)
TARGET := $(BIN).stripped
$(TARGET): $(BIN)
	$(CROSS)strip -o $@ $<
all: $(TARGET)
else
TARGET := $(BIN)
endif
.PHONY: test smoke test-all variants
test smoke: check $(TARGET)
	timeout 35 python3 -BE test.py $(TARGET) $(QEMU) $(SYSROOT)
test-all variants: $(SELECTIONS)
.PHONY: $(SELECTIONS)
$(SELECTIONS):
	$(MAKE) $(ARGS) BUILD_MODE=release test
	$(MAKE) $(ARGS) BUILD_MODE=debug test

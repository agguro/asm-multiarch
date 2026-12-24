ROOT := ../../..
PROGRAM := ip2hex
SOURCES := main.s ipv4.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath ipv4.s $(ROOT)/lib/networking
vpath write_span.s $(ROOT)/lib/io
include $(ROOT)/common/program.mk
ifeq ($(BUILD_MODE),release)
TARGET := $(BIN).stripped
$(TARGET): $(BIN)
	$(CROSS)strip -o $@ $<
all: $(TARGET)
else
TARGET := $(BIN)
endif
.PHONY: test smoke test-all
test smoke: check $(TARGET)
	python3 -BE test.py $(QEMU) -L $(SYSROOT) $(TARGET)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test

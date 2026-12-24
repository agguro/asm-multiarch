ROOT := ../../..
SOURCES := main.s write_span.s
TEST_COMMAND = python3 -BE test.py $(TARGET) $(QEMU) $(SYSROOT)
PROGRAM := bits
RELOCATIONS := 10
include $(ROOT)/common/bit.mk

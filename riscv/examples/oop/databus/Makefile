ROOT := ../../..
SOURCES := main.s write_span.s
TEST_COMMAND = python3 -BE test.py $(TARGET) $(QEMU) $(SYSROOT)
PROGRAM := databus
CONFIG ?= default
CONFIGS := default events
RELOCATIONS := 53
HEADERS := $(ROOT)/include/oop/databus.inc
ifeq ($(CONFIG),events)
OPTIONS := --defsym all_events=1
else ifneq ($(CONFIG),default)
$(error CONFIG must be default or events)
endif
include $(ROOT)/common/bit.mk

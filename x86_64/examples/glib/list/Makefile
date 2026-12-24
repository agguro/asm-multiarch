ROOT := ../../..
PROGRAM := list
SOURCES := main.s
EXPECTED_NEEDED := libglib-2.0.so.0 libc.so.6
PROGRAM_LIBS := $(addprefix -l:,$(EXPECTED_NEEDED))
include $(ROOT)/common/pie.mk

.PHONY: strip
strip: release
test smoke: check
	timeout 8 python3 -E test.py $(BIN)

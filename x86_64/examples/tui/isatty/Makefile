ROOT := ../../..
PROGRAM := isatty
SOURCES := main.s $(ROOT)/lib/io/write_span.s
EXPECTED_NEEDED := libgtk-3.so.0 libgobject-2.0.so.0 libc.so.6
PROGRAM_LIBS := $(addprefix -l:,$(EXPECTED_NEEDED))
include $(ROOT)/common/pie.mk

test smoke: check
	timeout 6 python3 -E test.py $(BIN)

.PHONY: gui-test
gui-test: check
	timeout 12 python3 -E $(ROOT)/tests/gui/window.py $(BIN)

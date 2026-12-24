ROOT := ../../..
PROGRAM := x11info
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
SOURCES := main.s
INCLUDES := $(ROOT)/include/macros/xlib.inc
EXPECTED_NEEDED := libX11.so.6 libc.so.6
PROGRAM_LIBS := -l:libX11.so.6 -l:libc.so.6
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)

.PHONY: gui-test
test smoke gui-test: check
	timeout 12 python3 -E $(ROOT)/tests/gui/x11info.py $(BIN)

.PHONY: callgrind
callgrind:
	+$(MAKE) MODE=debug check
	timeout 20 python3 -E $(ROOT)/tests/gui/x11info.py build/debug/x11info --callgrind

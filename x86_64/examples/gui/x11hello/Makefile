ROOT := ../../..
PROGRAM := x11hello
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
SOURCES := main.s
INCLUDES := $(ROOT)/include/macros/xlib.inc
EXPECTED_NEEDED := libX11.so.6
PROGRAM_LIBS := -l:libX11.so.6
include $(ROOT)/common/pie.mk
ifeq ($(MODE),debug)
AS_OPTIONS += -al=$(@:.o=.lst)
endif

.PHONY: gui-test
test smoke gui-test: check
	timeout 12 python3 -E $(ROOT)/tests/gui/x11hello.py $(BIN)

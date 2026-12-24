MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
SOURCES := main.s
INCLUDES := $(ROOT)/include/macros/gtk_window.inc
EXPECTED_NEEDED := libgtk-3.so.0 libgobject-2.0.so.0 libc.so.6
PROGRAM_LIBS = $(addprefix -l:,$(EXPECTED_NEEDED))
ifeq ($(LOGO),yes)
PICTURES := $(ROOT)/examples/gui/gtk3/resources/pictures
INCLUDES += $(ROOT)/include/macros/gtk_logo.inc
EXPECTED_NEEDED += libgdk_pixbuf-2.0.so.0
endif
include $(ROOT)/common/pie.mk
ifeq ($(LOGO),yes)
AS_OPTIONS += -I $(PICTURES)
$(OBJECTS): $(PICTURES)/logo.png
endif
$(OBJECTS): $(ROOT)/common/gtk_window.mk
ifeq ($(MODE),debug)
AS_OPTIONS += -al=$(@:.o=.lst)
endif

.PHONY: gui-test
test smoke gui-test: check
	timeout 12 python3 -E $(ROOT)/tests/gui/window.py $(BIN)

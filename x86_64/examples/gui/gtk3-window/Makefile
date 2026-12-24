ROOT := ../../..
PROGRAM := gtk3-window
SOURCES := main.s mainwindow.s
EXPECTED_NEEDED := libgtk-3.so.0 libgio-2.0.so.0 libgobject-2.0.so.0 libc.so.6
PROGRAM_LIBS := $(addprefix -l:,$(EXPECTED_NEEDED))
include $(ROOT)/common/pie.mk
GUI_TEST := timeout 15 python3 -E $(ROOT)/tests/gui/window.py
AUTO := build/automake/$(MODE)

.PHONY: no-debug automake-test gui-test
no-debug: release
test smoke gui-test: check
	$(GUI_TEST) $(BIN)
automake-test: check
	mkdir -p $(AUTO)/src $(AUTO)/out
	cp configure.ac Makefile.am $(SOURCES) $(AUTO)/src/
	cd $(AUTO)/src && autoreconf -fi
	cd $(AUTO)/out && ../src/configure
	+$(MAKE) -C $(AUTO)/out no-debug
	@set -e; for bin in $(AUTO)/out/window $(AUTO)/out/window-stripped; do \
	    readelf -dW $$bin | grep -q 'FLAGS_1.*PIE'; \
	    readelf -lW $$bin | grep -q 'GNU_STACK.* RW '; \
	    objdump -dr $$bin >/dev/null; \
	    $(GUI_TEST) $$bin; \
	done

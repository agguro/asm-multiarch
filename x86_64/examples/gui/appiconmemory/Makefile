ROOT := ../../..
VARIANT ?= subtree
ifeq ($(VARIANT),subtree)
PROGRAM := appiconmemory
else ifeq ($(VARIANT),archive)
PROGRAM := appiconmem
else
$(error VARIANT must be subtree or archive)
endif
CONFIG := $(VARIANT)
LOGO := yes
include $(ROOT)/common/gtk_window.mk
ifeq ($(VARIANT),subtree)
EXPECTED_NEEDED += libglib-2.0.so.0
endif
AS_OPTIONS += --defsym ARCHIVE=$(if $(filter archive,$(VARIANT)),1,0)

.PHONY: variants historical
variants:
	+$(MAKE) VARIANT=subtree test-all
	+$(MAKE) VARIANT=archive test-all
	+$(MAKE) VARIANT=subtree test
historical:
	+$(MAKE) VARIANT=archive MODE=debug CONFIG=historical check
	mkdir -p build/historical
	$(LD) -no-pie --dynamic-linker $(LOADER) -z noexecstack -z defs -o build/historical/appiconmem \
	    build/debug/historical/main.o -l:libgtk-3.so.0 -l:libgdk_pixbuf-2.0.so.0 -l:libgobject-2.0.so.0 -lc
	@readelf -hW build/historical/appiconmem | grep -q 'Type:.*EXEC'
	timeout 12 python3 -E $(ROOT)/tests/gui/window.py build/historical/appiconmem

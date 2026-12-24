ROOT := ../../..
CONFIG ?= fixture
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/bluetooth/address.s $(EXTRA)
INCLUDES := $(HEADERS)
include $(ROOT)/common/pie.mk
$(OBJECTS): ../bt.mk
ifeq ($(CONFIG),radio)
AS_OPTIONS += --defsym radio=1
test smoke:
	@echo "Radio execution excluded from automated tests" >&2
	@exit 1
else ifeq ($(CONFIG),fixture)
test smoke: check
	timeout 8 python3 -B -E $(TEST) $(BIN)
else
$(error CONFIG must be fixture or radio)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=fixture test-all
	+$(MAKE) CONFIG=radio MODE=release check
	+$(MAKE) CONFIG=radio MODE=debug check

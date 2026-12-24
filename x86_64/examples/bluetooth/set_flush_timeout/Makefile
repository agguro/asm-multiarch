PROGRAM := set_flush_timeout
CONFIG ?= fixture
ifeq ($(CONFIG),fixture)
include ../hci.mk
else ifeq ($(CONFIG),radio)
ROOT := ../../..
SOURCES := radio.s $(ROOT)/lib/bluetooth/address.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
test smoke:
	@echo 'Hardware execution is excluded from automatic tests.' >&2
	@exit 1
else
$(error CONFIG must be fixture or radio)
endif
.PHONY: variants
variants:
	+$(MAKE) CONFIG=fixture test-all
	+$(MAKE) CONFIG=radio MODE=release check
	+$(MAKE) CONFIG=radio MODE=debug check

ROOT := ../../..
PROGRAM := quadraticequations
SOURCES := main.s $(ROOT)/lib/io/write_span.s
SOURCES += $(ROOT)/lib/cgi/environment.s $(ROOT)/lib/cgi/post.s
INCLUDES := request.inc fraction.inc
CONFIG := $(LINK)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(LINK),static)
LD_OPTIONS += --no-dynamic-linker
endif
.PHONY: variants
variants:
	+$(MAKE) test-all
	+$(MAKE) LINK=static test-all
test smoke: check
	python3 test.py $(BIN)

.PHONY: probe
probe: debug
	python3 probe.py build/debug/$(if $(CONFIG),$(CONFIG)/)$(PROGRAM)

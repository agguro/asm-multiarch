ifeq ($(PROGRAM),)
MODE ?= release
.PHONY: all pair speak tick check smoke test release debug test-all size disasm clean
all check pair: speak tick
speak tick:
	+$(MAKE) PROGRAM=$@ MODE=$(MODE) check
release debug:
	+$(MAKE) MODE=$@ pair
test smoke: pair
	timeout 12 python3 -E test.py build/$(MODE)
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
size disasm:
	+$(MAKE) PROGRAM=speak $@
	+$(MAKE) PROGRAM=tick $@
clean:
	$(RM) -r build
else
ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s
CONFIG := $(PROGRAM)
include $(ROOT)/common/pie.mk
ifeq ($(PROGRAM),speak)
AS_OPTIONS += --defsym speaker=1
else ifneq ($(PROGRAM),tick)
$(error PROGRAM must be speak or tick)
endif
AS_OPTIONS += -al=$(@:.o=.lst)
endif

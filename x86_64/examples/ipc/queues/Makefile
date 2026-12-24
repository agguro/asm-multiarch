ifeq ($(PROGRAM),)
MODE ?= release
.PHONY: all pair kirk spock check smoke test release debug test-all size disasm clean
all check pair: kirk spock
kirk spock:
	+$(MAKE) PROGRAM=$@ MODE=$(MODE) check
release debug:
	+$(MAKE) MODE=$@ pair
test smoke: pair
	timeout 12 python3 -E test.py build/$(MODE)
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
size disasm:
	+$(MAKE) PROGRAM=kirk $@
	+$(MAKE) PROGRAM=spock $@
clean:
	$(RM) -r build
else
ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/ipc/ipc_key.s
CONFIG := $(PROGRAM)
include $(ROOT)/common/pie.mk
ifeq ($(PROGRAM),kirk)
AS_OPTIONS += --defsym sender=1
else ifneq ($(PROGRAM),spock)
$(error PROGRAM must be kirk or spock)
endif
AS_OPTIONS += -al=$(@:.o=.lst)
endif

SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/macros/show_u128.inc
PROBE := $(ROOT)/tests/conversion/probe_u128.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): $(ROOT)/common/show_u128.mk

$(DIR)/probe_u128.o: $(PROBE) Makefile $(ROOT)/common/show_u128.mk $(ROOT)/common/pie.mk
	@mkdir -p $(@D)
	$(AS) $(AS_OPTIONS) -o $@ $<

$(DIR)/probe.so: $(DIR)/probe_u128.o $(OBJECTS)
	$(LD) -shared -z defs -z text -z noexecstack -o $@ $^

test smoke: check $(DIR)/probe.so
	python3 $(ROOT)/tools/style.py $(PROBE)
	timeout 8 python3 -E $(ROOT)/tests/conversion/show_u128.py $(BIN) $(DIR)/probe.so

.PHONY: profile
profile: debug
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes \
	    --callgrind-out-file=build/debug/callgrind.out.%p ./build/debug/$(PROGRAM)

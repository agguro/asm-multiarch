ROOT := ../../..
PROGRAM := bin2bcd
SOURCES := main.s convert.s $(ROOT)/lib/math/nlz_bisect.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)

$(DIR)/probe.so: $(DIR)/convert.o $(DIR)/nlz_bisect.o
	$(LD) -shared -z defs -z text -z noexecstack -o $@ $^

test smoke: check $(DIR)/probe.so
	timeout 10 python3 -E test.py $(BIN) $(DIR)/probe.so

.PHONY: profile
profile: debug
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes \
	    --callgrind-out-file=build/debug/callgrind.out.%p ./build/debug/$(PROGRAM)

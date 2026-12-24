ROOT := ../../..
PROGRAM := josephus
SOURCES := main.s $(ROOT)/lib/math/josephus.s $(ROOT)/lib/math/nlz_bisect.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk

$(DIR)/probe.so: $(DIR)/josephus.o $(DIR)/nlz_bisect.o
	$(LD) -shared -Bsymbolic-functions -z text -z defs -z noexecstack -o $@ $^
check: $(DIR)/probe.so
test: check
	timeout 8 python3 -E test.py $(DIR)
smoke: check
	timeout 3 $(BIN)
pristine: clean

# Unsigned integer formatting. Keep debug and normal objects independent.
AS = as
LD = ld
AR = ar
NAMES := bcd_x87 bcd_rotate hex_legacy bcd_reverse bin2hex_vectors bin2hexascii bin2hexascii_uint8 bin2bcd_lanes bin2bcd bin2bcdU bin2bcdP bin2bcd_big $(addprefix bcd2bin_uint,4 8 16 32 64 128) bcd2ascii u64toa u64tohex u64tobin
OBJ := $(addprefix build/,$(addsuffix .o,$(NAMES)))
DEV := $(addprefix build/dev/,$(addsuffix .o,$(NAMES)))
TESTS := ../../tests/conversion
LINK = -shared -z text -z defs -z noexecstack
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/format.a build/format.so build/format-dev.so build/format-dev.a
vpath format_probe.s $(TESTS)
build/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
build/dev/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -g -o $@ $<
build/format-dev.a: $(DEV)
	$(AR) rcs $@ $^
build/format.a: $(OBJ)
	$(AR) rcs $@ $^
build/format.so: $(OBJ)
	$(LD) $(LINK) -o $@ $^
build/format-dev.so: $(DEV)
	$(LD) $(LINK) -o $@ $^
build/format_probe.so: build/format_probe.o
	$(LD) $(LINK) -o $@ $^
check: all build/format_probe.so
	python3 ../../tools/style.py $(addsuffix .s,$(NAMES)) $(TESTS)/format_probe.s
	@set -e; for f in build/format.so build/format-dev.so build/format_probe.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(OBJ) $(DEV) build/format_probe.o >/dev/null
test: check
	timeout 15 python3 -E $(TESTS)/format_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/format_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/bcd_ascii_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/bcd_ascii_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/bcd_binary_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/bcd_binary_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/big_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/big_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/packed_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/packed_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/unpacked_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/unpacked_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/reciprocal_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/reciprocal_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/hex_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/hex_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/legacy_hex_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/legacy_hex_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/legacy_packed_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/legacy_packed_test.py build/format-dev.so
	timeout 15 python3 -E $(TESTS)/x87_test.py build/format.so
	timeout 15 python3 -E $(TESTS)/x87_test.py build/format-dev.so
smoke: check
	timeout 5 python3 -E $(TESTS)/format_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/bcd_ascii_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/bcd_binary_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/big_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/packed_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/unpacked_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/reciprocal_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/hex_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/legacy_hex_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/legacy_packed_test.py build/format.so smoke
	timeout 5 python3 -E $(TESTS)/x87_test.py build/format.so smoke
size: all
	size $(OBJ)
disasm: all
	objdump -dr $(OBJ)
clean:
	$(RM) -r build

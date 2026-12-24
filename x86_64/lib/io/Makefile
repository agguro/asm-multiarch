# Local copies of the two dependencies keep parallel builds independent.
AS = as
LD = ld
AR = ar
NAMES := read_exact write_string_bytes print print_stringz print_uint8array write_span strlen u64toa
OBJ := $(addprefix build/,$(addsuffix .o,$(NAMES)))
DEV := $(addprefix build/dev/,$(addsuffix .o,$(NAMES)))
LINK := -shared -Bsymbolic-functions -z defs -z text -z noexecstack
vpath strlen.s ../strings
vpath u64toa.s ../conversion
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/io.a build/io.so build/io-dev.so
build/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
build/dev/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -g -o $@ $<
build/io.a: $(OBJ)
	$(AR) rcs $@ $^
build/io.so: $(OBJ)
	$(LD) $(LINK) -o $@ $^
build/io-dev.so: $(DEV)
	$(LD) $(LINK) -o $@ $^
check: all
	python3 ../../tools/style.py read_exact.s write_string_bytes.s print.s print_stringz.s print_uint8array.s write_span.s ../strings/strlen.s ../conversion/u64toa.s
	@set -e; for f in build/io.so build/io-dev.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(OBJ) $(DEV) >/dev/null
test: check
	timeout 6 python3 -BE ../../tests/io/input_test.py build/io.so build/io-dev.so
	timeout 10 python3 -E ../../tests/io/output_test.py build/io.so
	timeout 10 python3 -E ../../tests/io/output_test.py build/io-dev.so
smoke: check
	timeout 5 python3 -E ../../tests/io/output_test.py build/io.so smoke
size: all
	size $(OBJ)
disasm: all
	objdump -dr $(OBJ)
clean:
	$(RM) -r build

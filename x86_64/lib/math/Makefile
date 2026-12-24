# Linux AMD64 bit operations.
AS = as
LD = ld
AR = ar
NAMES := josephus nlz_bisect nlz popcount signed_rotate xorshift_step
OBJ := $(addprefix build/,$(addsuffix .o,$(NAMES)))
DEV := $(addprefix build/dev/,$(addsuffix .o,$(NAMES)))
LINK := -shared -Bsymbolic-functions -z defs -z text -z noexecstack
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/bits.a build/bits.so build/bits-dev.so
build/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
build/dev/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -g -o $@ $<
build/bits.a: $(OBJ)
	$(AR) rcs $@ $^
build/bits.so: $(OBJ)
	$(LD) $(LINK) -o $@ $^
build/bits-dev.so: $(DEV)
	$(LD) $(LINK) -o $@ $^
check: all
	python3 ../../tools/style.py $(addsuffix .s,$(NAMES))
	@set -e; for f in build/bits.so build/bits-dev.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(OBJ) $(DEV) >/dev/null
test: check
	timeout 10 python3 -E ../../tests/math/bits_test.py build/bits.so
	timeout 10 python3 -E ../../tests/math/bits_test.py build/bits-dev.so
smoke: check
	timeout 5 python3 -E ../../tests/math/bits_test.py build/bits.so smoke
size: all
	size $(OBJ)
disasm: all
	objdump -dr $(OBJ)
clean:
	$(RM) -r build

SHUFFLES := fisher_yates_shuffle sattolo_shuffle merge_shuffle
SHUF := $(addprefix build/,$(addsuffix .o,$(SHUFFLES)))
SHUF_DEV := $(addprefix build/dev/,$(addsuffix .o,$(SHUFFLES)))
FIX := $(addprefix build/fixed/,$(addsuffix .o,$(SHUFFLES)))
.PHONY: shuffle-check shuffle-test shuffle-smoke shuffle-size shuffle-disasm
all: build/shuffle.a build/shuffle.so build/shuffle-dev.so
build/shuffle.a: $(SHUF)
	$(AR) rcs $@ $^
build/shuffle.so: $(SHUF)
	$(LD) $(LINK) -o $@ $^
build/shuffle-dev.so: $(SHUF_DEV)
	$(LD) $(LINK) -o $@ $^
build/fixed/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack --defsym TEST_TICK=985 -o $@ $<
build/shuffle-fixed.so: $(FIX)
	$(LD) $(LINK) -o $@ $^
shuffle-check: all build/shuffle-fixed.so
	python3 ../../tools/style.py $(addsuffix .s,$(SHUFFLES))
	@set -e; for f in build/shuffle.so build/shuffle-dev.so build/shuffle-fixed.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(SHUF) $(SHUF_DEV) $(FIX) >/dev/null
shuffle-test: shuffle-check
	timeout 10 python3 -E ../../tests/math/shuffle_test.py
shuffle-smoke: shuffle-check
	timeout 5 python3 -E ../../tests/math/shuffle_test.py smoke
shuffle-size: all
	size $(SHUF)
shuffle-disasm: all
	objdump -dr $(SHUF)
check: shuffle-check
test: shuffle-test
smoke: shuffle-smoke
size: shuffle-size
disasm: shuffle-disasm

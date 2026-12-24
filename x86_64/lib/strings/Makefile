# Linux AMD64 length and ASCII case families.
AS = as
LD = ld
AR = ar
LOADER ?= /lib64/ld-linux-x86-64.so.2
OBJECTS := build/strlen.o build/strlen_sse2.o
LINK := -z noexecstack -z text -z defs
vpath length_test.s ../../tests/strings
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/length.a build/length.so
build/%.o: %.s Makefile
	@mkdir -p build
	$(AS) --64 --fatal-warnings --noexecstack -g -o $@ $<
build/length.a: $(OBJECTS)
	$(AR) rcs $@ $^
build/length.so: $(OBJECTS)
	$(LD) $(LINK) -shared -o $@ $^
build/length_test: build/length_test.o build/length.a
	$(LD) $(LINK) -pie --dynamic-linker $(LOADER) -o $@ $^
length-check: all build/length_test
	python3 ../../tools/style.py strlen.s strlen_sse2.s ../../tests/strings/length_test.s
	@readelf -dW build/length_test | grep -q 'FLAGS_1.*PIE'
	@for f in build/length.so build/length_test; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64' || exit 1; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW ' || exit 1; \
	  ! readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED' || exit 1; done
	@objdump -dr $(OBJECTS) build/length_test.o >/dev/null
	@nm -D --defined-only build/length.so
length-test: length-check
	timeout 3 build/length_test
length-disasm: all
	objdump -dr $(OBJECTS)
length-size: all
	size $(OBJECTS)
clean:
	$(RM) -r build

CASE ?= all
CASE_NAMES := $(foreach op,toupper tolower switchcase,$(op) $(addprefix $(op)_,gpr xmm ymm zmm)) switchcase_branch
CASE_OBJ := $(addprefix build/,$(addsuffix .o,$(CASE_NAMES)))
CASE_DEV := $(addprefix build/dev/,$(addsuffix .o,$(CASE_NAMES)))
CASE_INC := ../../include/macros/ascii_case.inc
vpath case_probe.s ../../tests/strings
.PHONY: length-check length-test length-disasm length-size case-test case-check
all: build/case.a build/case-dev.a build/case.so
$(CASE_OBJ) $(CASE_DEV): $(CASE_INC)
$(CASE_OBJ): build/%.o: %.s Makefile
	@mkdir -p build
	$(AS) --64 --fatal-warnings --noexecstack -I ../../include -o $@ $<
$(CASE_DEV): build/dev/%.o: %.s Makefile
	@mkdir -p build/dev
	$(AS) --64 --fatal-warnings --noexecstack -g -I ../../include -o $@ $<
build/case.a: $(CASE_OBJ)
	$(AR) rcs $@ $^
build/case-dev.a: $(CASE_DEV)
	$(AR) rcs $@ $^
build/case.so: $(CASE_OBJ)
	$(LD) $(LINK) -shared -o $@ $^
build/case_probe.so: build/case_probe.o
	$(LD) $(LINK) -shared -o $@ $^
case-check: build/case-dev.so build/case.a build/case-dev.a build/case.so build/case_probe.so
	python3 ../../tools/style.py $(addsuffix .s,$(CASE_NAMES)) $(CASE_INC) ../../tests/strings/case_probe.s
	@for f in build/case.so build/case-dev.so build/case_probe.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64' || exit 1; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW ' || exit 1; \
	  ! readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED' || exit 1; done
	@objdump -dr $(CASE_OBJ) $(CASE_DEV) build/case_probe.o >/dev/null
	@nm -D --defined-only build/case.so
case-test: case-check
	timeout 20 python3 -E ../../tests/strings/case_test.py $(CASE) build/case.so
	timeout 20 python3 -E ../../tests/strings/case_test.py $(CASE) build/case-dev.so
check: length-check case-check
test: length-test case-test
smoke: length-test case-check
	timeout 5 python3 -E ../../tests/strings/case_test.py gpr build/case.so
disasm: length-disasm
	objdump -dr $(CASE_OBJ)
size: length-size
	size $(CASE_OBJ)
build/case-dev.so: $(CASE_DEV)
	$(LD) $(LINK) -shared -o $@ $^

SDE ?= /opt/sde/sde64
.PHONY: case-test-sde
case-test-sde: case-check
	timeout 120 $(SDE) -skx -- python3 -E ../../tests/strings/case_test.py zmm build/case.so --sde-skx
	timeout 120 $(SDE) -skx -- python3 -E ../../tests/strings/case_test.py zmm build/case-dev.so --sde-skx

.PHONY: palindrome-check
all: build/palindrome.a build/palindrome.so
build/palindrome.a: build/palindrome.o build/strlen.o
	$(AR) rcs $@ $^
build/palindrome.so: build/palindrome.o build/strlen.o
	$(LD) $(LINK) -shared -Bsymbolic-functions -o $@ $^
palindrome-check: build/palindrome.a build/palindrome.so
	python3 ../../tools/style.py palindrome.s
	@readelf -lW build/palindrome.so | grep -q 'GNU_STACK.* RW '
	@! readelf -dW build/palindrome.so | grep -Eq 'TEXTREL|NEEDED'
	@objdump -dr build/palindrome.o >/dev/null
	@nm -D --defined-only build/palindrome.so
check test: palindrome-check

# Linux AMD64 system calls.
AS = as
LD = ld
AR = ar
NAMES := sleep pagesize ftok
INCLUDES := ../../include/linux/time.inc ../../include/linux/mapping.inc ../../include/linux/file.inc
OBJ := $(addprefix build/,$(addsuffix .o,$(NAMES)))
DEV := $(addprefix build/dev/,$(addsuffix .o,$(NAMES)))
LINK := -shared -Bsymbolic-functions -z defs -z text -z noexecstack
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/system.a build/system.so build/system-dev.so
build/%.o: %.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(AS) --64 -I ../../include --fatal-warnings --noexecstack -o $@ $<
build/dev/%.o: %.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(AS) --64 -I ../../include --fatal-warnings --noexecstack -g -o $@ $<
build/system.a: $(OBJ)
	$(AR) rcs $@ $^
build/system.so: $(OBJ)
	$(LD) $(LINK) -o $@ $^
build/system-dev.so: $(DEV)
	$(LD) $(LINK) -o $@ $^
check: all
	python3 ../../tools/style.py $(addsuffix .s,$(NAMES)) $(INCLUDES)
	@set -e; for f in build/system.so build/system-dev.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(OBJ) $(DEV) >/dev/null
test: check
	timeout 10 python3 -E ../../tests/system/sleep_test.py build/system.so
	timeout 10 python3 -E ../../tests/system/sleep_test.py build/system-dev.so
	timeout 10 python3 -E ../../tests/system/pagesize_test.py build/system.so
	timeout 10 python3 -E ../../tests/system/pagesize_test.py build/system-dev.so
	timeout 10 python3 -E ../../tests/system/ftok_test.py build/system.so
	timeout 10 python3 -E ../../tests/system/ftok_test.py build/system-dev.so
smoke: check
	timeout 5 python3 -E ../../tests/system/sleep_test.py build/system.so smoke
	timeout 5 python3 -E ../../tests/system/pagesize_test.py build/system.so smoke
	timeout 5 python3 -E ../../tests/system/ftok_test.py build/system.so smoke
size: all
	size $(OBJ)
disasm: all
	objdump -dr $(OBJ)
clean:
	$(RM) -r build

# Link the startup object only with a main provider, outside the shared library.
vpath entry.s ../../tests/system
all: build/start_main.o build/dev/start_main.o
build/entry: build/start_main.o build/entry.o
	$(LD) -pie --no-dynamic-linker -z noexecstack -z text -o $@ $^
build/dev/entry: build/dev/start_main.o build/dev/entry.o
	$(LD) -pie --no-dynamic-linker -z noexecstack -z text -o $@ $^
.PHONY: entry-check entry-test
entry-check: build/entry build/dev/entry
	python3 ../../tools/style.py start_main.s ../../tests/system/entry.s
	@set -e; for f in $^; do \
	  readelf -dW $$f | grep -q 'FLAGS_1.*PIE'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  objdump -dr $$f >/dev/null; done
entry-test: entry-check
	@set -e; for f in build/entry build/dev/entry; do \
	  status=0; timeout 3 env -i K=V $$f A B || status=$$?; \
	  test $$status -eq 37; echo "$$f startup arguments and status passed"; done
check: entry-check
test: entry-test

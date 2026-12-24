# Linux AMD64 Gregorian calendar routines.
AS = as
LD = ld
AR = ar
NAMES := daysinmonth leapyear quadrimester semester shiftedmonth trimester weekend
OBJ := $(addprefix build/,$(addsuffix .o,$(NAMES)))
DEV := $(addprefix build/dev/,$(addsuffix .o,$(NAMES)))
LINK := -shared -Bsymbolic-functions -z defs -z text -z noexecstack
.PHONY: all check test smoke size disasm clean
.DELETE_ON_ERROR:
all: build/calendar.a build/calendar.so build/calendar-dev.so
build/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
build/dev/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -g -o $@ $<
build/calendar.a: $(OBJ)
	$(AR) rcs $@ $^
build/calendar.so: $(OBJ)
	$(LD) $(LINK) -o $@ $^
build/calendar-dev.so: $(DEV)
	$(LD) $(LINK) -o $@ $^
check: all
	python3 ../../tools/style.py $(addsuffix .s,$(NAMES))
	@set -e; for f in build/calendar.so build/calendar-dev.so; do \
	  readelf -h $$f | grep -q 'Machine:.*X86-64'; \
	  readelf -h $$f | grep -q 'Type:.*DYN'; \
	  readelf -lW $$f | grep -q 'GNU_STACK.* RW '; \
	  if readelf -dW $$f | grep -Eq 'TEXTREL|NEEDED'; then exit 1; fi; \
	  nm -D --defined-only $$f; done
	@objdump -dr $(OBJ) $(DEV) >/dev/null
test: check
	timeout 10 python3 -E ../../tests/time/calendar_test.py build/calendar.so
	timeout 10 python3 -E ../../tests/time/calendar_test.py build/calendar-dev.so
smoke: check
	timeout 5 python3 -E ../../tests/time/calendar_test.py build/calendar.so smoke
size: all
	size $(OBJ)
disasm: all
	objdump -dr $(OBJ)
clean:
	$(RM) -r build

# Build the helpers extracted from examples as separate PIC objects.
ROOT := ../..
AS = as
LD = ld
AR = ar
MODE ?= release
ifeq ($(MODE),debug)
DWARF := -g
else ifneq ($(MODE),release)
$(error MODE must be debug or release)
endif
DIR := build/$(MODE)
LIB := $(DIR)/$(MODULE)
OBJECTS := $(addprefix $(DIR)/,$(SOURCES:.s=.o))
.PHONY: all clean check test test-all debug release size disasm smoke
.DELETE_ON_ERROR:
all: $(LIB).a $(LIB).so
debug release:
	+$(MAKE) MODE=$@ all
$(DIR)/%.o: %.s Makefile $(ROOT)/common/support.mk $(HEADERS)
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -I $(ROOT)/include $(DWARF) -o $@ $<
$(LIB).a: $(OBJECTS)
	$(RM) $@
	$(AR) rcs $@ $^
$(LIB).so: $(OBJECTS)
	$(LD) -shared -Bsymbolic-functions -z noexecstack -z defs -z text -o $@ $^
check: all
	python3 -BE $(ROOT)/tools/style.py $(SOURCES) $(HEADERS)
	@readelf -hW $(LIB).so | grep -q 'Machine:.*X86-64'
	@readelf -hW $(LIB).so | grep -q 'Type:.*DYN'
	@readelf -lW $(LIB).so | grep -q 'GNU_STACK.* RW '
	@! readelf -dW $(LIB).so | grep -Eq 'NEEDED|TEXTREL'
	@test "$$(nm -D --defined-only $(LIB).so | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(EXPORTS))"
	@objdump -dr $(OBJECTS) >/dev/null
	@readelf -rW $(OBJECTS) $(LIB).so >/dev/null
test: check
smoke: test
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
size: all
	size $(OBJECTS)
disasm: all
	objdump -dr $(OBJECTS)
clean:
	$(RM) -r build

ifeq ($(PROBE),yes)
$(DIR)/probe: $(DIR)/probe.o $(LIB).a
	$(LD) -pie --dynamic-linker /lib64/ld-linux-x86-64.so.2 -z noexecstack -z text -z defs -o $@ $^
.PHONY: check-probe
check: check-probe
check-probe: $(DIR)/probe
	python3 -BE $(ROOT)/tools/style.py probe.s
	@readelf -dW $(DIR)/probe | grep -q 'FLAGS_1.*PIE'
	@readelf -lW $(DIR)/probe | grep -q 'GNU_STACK.* RW '
endif

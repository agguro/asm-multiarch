ROOT := ../../..
AS = as
LD = ld
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
VARIANT ?= got
ifeq ($(VARIANT),got)
WITH_GOT := 1
else ifeq ($(VARIANT),staging)
WITH_GOT := 0
else
$(error VARIANT must be got or staging)
endif
ifeq ($(MODE),debug)
DEBUG_FLAGS := -g
else ifneq ($(MODE),release)
$(error MODE must be debug or release)
endif
DIR := build/$(MODE)/$(VARIANT)
OBJ := $(DIR)/libpyfunctions.o
SONAME := libpyfunctions.so
SO := $(DIR)/$(SONAME).1.0.0
LINKS := $(DIR)/$(SONAME) $(DIR)/$(SONAME).1 $(DIR)/$(SONAME).1.0
.PHONY: all release debug check test smoke test-all demo disasm size clean
.DELETE_ON_ERROR:
all: $(LINKS)
release debug:
	+$(MAKE) MODE=$@ all
$(OBJ): libpyfunctions.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack $(DEBUG_FLAGS) --defsym WITH_GOT=$(WITH_GOT) -o $@ $<
$(SO): $(OBJ)
	$(LD) -shared -soname $(SONAME) -z text -z defs -z noexecstack -o $@ $<
$(LINKS): $(SO)
	ln -sfn $(notdir $<) $@
check: all
	python3 $(ROOT)/tools/style.py libpyfunctions.s
	@readelf -hW $(SO) | grep -q 'Machine:.*X86-64'
	@readelf -lW $(SO) | grep -q 'GNU_STACK.* RW '
	@readelf -dW $(SO) | grep SONAME | grep -Fq '[$(SONAME)]'
	@! readelf -dW $(SO) | grep -Eq 'TEXTREL|NEEDED|RPATH|RUNPATH'
	@test "$$(nm -D --defined-only $(SO) | awk '{print $$3}')" = square
	@objdump -dr $(OBJ) >/dev/null
	@readelf -rW $(OBJ) $(SO) >/dev/null
test smoke: check
	timeout 5 python3 -EB $(ROOT)/tests/bindings/square.py $(DIR)
demo: all
	python3 -EB main.py $(MODE) $(VARIANT)
test-all:
	+$(MAKE) MODE=release VARIANT=got test
	+$(MAKE) MODE=debug VARIANT=got test
	+$(MAKE) MODE=release VARIANT=staging test
	+$(MAKE) MODE=debug VARIANT=staging test
disasm: all
	objdump -dr $(OBJ)
size: all
	size $(OBJ)
clean:
	$(RM) -r build

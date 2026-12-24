ROOT := ../..
AS = as
LD = ld
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
BINDING ?= default
ifeq ($(BINDING),default)
BIND_FLAGS :=
else ifeq ($(BINDING),symbolic)
BIND_FLAGS := -Bsymbolic
else
$(error BINDING must be default or symbolic)
endif
ifeq ($(MODE),debug)
DEBUG_FLAGS := -g
else ifneq ($(MODE),release)
$(error MODE must be debug or release)
endif
DIR := build/$(MODE)/$(BINDING)
OBJ := $(DIR)/libshared.o
SONAME := libshared.so
SO := $(DIR)/$(SONAME).1.0.0
LINKS := $(DIR)/$(SONAME) $(DIR)/$(SONAME).1 $(DIR)/$(SONAME).1.0 $(DIR)/shared.so
.PHONY: all release debug check test smoke test-all disasm size clean
.DELETE_ON_ERROR:
all: $(LINKS)
shortcuts: $(LINKS)
.PHONY: shortcuts
release debug:
	+$(MAKE) MODE=$@ all
$(OBJ): shared.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack $(DEBUG_FLAGS) -o $@ $<
$(SO): $(OBJ)
	$(LD) $(BIND_FLAGS) -shared -z relro -soname $(SONAME) -z text -z defs -z noexecstack -o $@ $< -l:libglib-2.0.so.0 -l:libc.so.6
$(LINKS): $(SO)
	ln -sfn $(notdir $<) $@
check: all
	python3 $(ROOT)/tools/style.py shared.s
	@readelf -hW $(SO) | grep -q 'Machine:.*X86-64'
	@readelf -lW $(SO) | grep -q 'GNU_STACK.* RW '
	@readelf -dW $(SO) | grep SONAME | grep -Fq '[$(SONAME)]'
	@! readelf -dW $(SO) | grep -Eq 'TEXTREL|RPATH|RUNPATH'
	@test "$$(nm -D --defined-only $(SO) | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "getversion getversionstring1 getversionstring2 printversionstring1 printversionstring2 versionstring1"
	@objdump -dr $(OBJ) >/dev/null
	@readelf -rW $(OBJ) $(SO) >/dev/null
test smoke: check
	timeout 5 python3 -EB $(ROOT)/tests/libraries/shared.py $(DIR)
test-all:
	+$(MAKE) MODE=release BINDING=default test
	+$(MAKE) MODE=debug BINDING=default test
	+$(MAKE) MODE=release BINDING=symbolic test
	+$(MAKE) MODE=debug BINDING=symbolic test
disasm: all
	objdump -dr $(OBJ)
size: all
	size $(OBJ)
clean:
	$(RM) -r build

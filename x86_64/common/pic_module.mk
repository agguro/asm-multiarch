# A standalone PIC module with no runtime dependencies.
AS = as
TEST_GROUP ?= gui
LD = ld
AR = ar
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
ifneq ($(MODE),release)
ifneq ($(MODE),debug)
$(error MODE must be release or debug)
endif
endif
DIR := build/$(MODE)$(if $(CONFIG),/$(CONFIG))
OBJ := $(DIR)/$(MODULE).o
SO := $(DIR)/$(MODULE).so
LIB := $(DIR)/$(MODULE).a
.PHONY: all release debug check test smoke test-all disasm size clean
.DELETE_ON_ERROR:
all: $(LIB) $(SO)
release debug:
	+$(MAKE) MODE=$@ all
$(OBJ): $(MODULE).s Makefile $(ROOT)/common/pic_module.mk
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack $(MODULE_ASFLAGS) $(if $(filter debug,$(MODE)),-g) -o $@ $<
$(LIB): $(OBJ)
	$(AR) rcs $@ $<
$(SO): $(OBJ)
	$(LD) -shared -z text -z defs -z noexecstack -o $@ $<
check: all
	python3 $(ROOT)/tools/style.py $(MODULE).s
	@readelf -hW $(SO) | grep -q 'Machine:.*X86-64'
	@readelf -lW $(SO) | grep -q 'GNU_STACK.* RW '
	@! readelf -dW $(SO) | grep -Eq 'TEXTREL|NEEDED'
	@test "$$(nm -D --defined-only $(SO) | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(EXPORTS))"
	@objdump -dr $(OBJ) >/dev/null
	@readelf -rW $(OBJ) $(SO) >/dev/null
test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/$(TEST_GROUP)/$(MODULE).py $(SO)
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
disasm: all
	objdump -dr $(OBJ)
size: all
	size $(OBJ)
clean:
	$(RM) -r build

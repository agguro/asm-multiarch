# CRT-free Linux AMD64 programs. Set ROOT, PROGRAM and SOURCES before including.
# Source basenames must be unique; every artifact lives under the local build/.
AS = as
LD = ld
LOADER ?= /lib64/ld-linux-x86-64.so.2
MODE ?= release
ifeq ($(filter release debug,$(MODE)),)
$(error MODE must be debug or release)
endif
ifneq ($(words $(MODE)),1)
$(error choose a single MODE)
endif
ifneq ($(words $(SOURCES)),$(words $(sort $(notdir $(SOURCES)))))
$(error SOURCES must have distinct basenames)
endif
DIR := build/$(MODE)$(if $(CONFIG),/$(CONFIG))
BIN := $(DIR)/$(PROGRAM)
OBJECTS := $(addprefix $(DIR)/,$(notdir $(SOURCES:.s=.o)))
vpath %.s $(sort $(dir $(SOURCES)))
AS_OPTIONS = --64 --fatal-warnings --noexecstack -I $(ROOT)/include $(if $(filter debug,$(MODE)),-g)
LD_OPTIONS = -pie --dynamic-linker $(LOADER) -z noexecstack -z text -z defs
.PHONY: all debug release check test smoke size disasm clean test-all
.DELETE_ON_ERROR:
all: $(BIN)
debug release:
	+$(MAKE) MODE=$@ all
$(DIR)/%.o: %.s Makefile $(ROOT)/common/pie.mk $(INCLUDES)
	@mkdir -p $(@D)
	$(AS) $(AS_OPTIONS) -o $@ $<
$(BIN): $(OBJECTS)
	$(LD) $(LD_OPTIONS) $(if $(filter release,$(MODE)),-s) -o $@ $^ $(PROGRAM_LIBS)
check: all
	python3 $(ROOT)/tools/style.py $(SOURCES) $(INCLUDES)
	@readelf -hW $(BIN) | grep -q 'Class:.*ELF64'
	@readelf -hW $(BIN) | grep -q 'Machine:.*X86-64'
	@readelf -hW $(BIN) | grep -Eq 'Entry point address: +0x[1-9a-f]'
ifeq ($(FIXED_LAYOUT),yes)
	@readelf -hW $(BIN) | grep -q 'Type:.*EXEC'
else
	@readelf -dW $(BIN) | grep -q 'FLAGS_1.*PIE'
endif
	@readelf -lW $(BIN) | grep -q 'GNU_STACK.* RW '
	@! readelf -dW $(BIN) | grep -q TEXTREL
	@test "$$(readelf -dW $(BIN) | sed -n 's/.*(NEEDED).*\[\(.*\)\].*/\1/p' | LC_ALL=C sort | xargs)" = "$(sort $(EXPECTED_NEEDED))"
	@nm $(OBJECTS) | grep -q ' T _start$$'
	@readelf -rW $(OBJECTS) $(BIN) >/dev/null
	@objdump -dr $(OBJECTS) $(BIN) >/dev/null
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
size: all
	size $(BIN)
disasm: all
	objdump -dr $(BIN)
clean:
	$(RM) -r build

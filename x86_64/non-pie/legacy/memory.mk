AS = as
LD = ld
MODE ?= release
RUNNER ?= qemu-i386 -cpu max
ISA ?= auto
DIR := build/$(MODE)/$(ISA)
BIN := $(DIR)/test
SOURCES := test.s $(ROUTINES)
vpath %.s .. ../memcpy
OBJECTS := $(addprefix $(DIR)/,$(SOURCES:.s=.o))
ASFLAGS := --32 --fatal-warnings --noexecstack -I .. --defsym $(OP)=1 --defsym $(ISA)=1
ifeq ($(MODE),debug)
ASFLAGS += -g
else ifneq ($(MODE),release)
$(error Unsupported mode)
endif
ifeq ($(filter $(ISA),$(SUPPORTED)),)
$(error Unsupported ISA)
endif
.PHONY: all test check smoke variants debug release disasm size clean
.DELETE_ON_ERROR:
all: $(BIN)
$(DIR)/%.o: %.s ../memory.mk Makefile $(HEADERS)
	@mkdir -p $(@D)
	$(AS) $(ASFLAGS) -o $@ $<
$(BIN): $(OBJECTS)
	$(LD) -m elf_i386 -no-pie -z noexecstack -o $@ $^
check: all
	python3 ../../../tools/style.py $(foreach f,$(SOURCES),$(firstword $(wildcard $(f) ../$(f) ../memcpy/$(f)))) $(HEADERS)
	@readelf -hW $(BIN) | grep -q 'Class:.*ELF32'
	@readelf -hW $(BIN) | grep -q 'Type:.*EXEC'
	@readelf -hW $(BIN) | grep -q 'Machine:.*80386'
	@readelf -lW $(BIN) | grep -q 'GNU_STACK.* RW '
	@! readelf -lW $(BIN) | grep -Eq 'INTERP|RWE'
	@readelf -rW $(OBJECTS) >/dev/null
	@test -z "$$(nm -u $(BIN))"
	@nm $(BIN) | grep -q " T _start$$"
	@objdump -dr $(OBJECTS) >/dev/null
test smoke: check
	timeout 20 $(RUNNER) $(BIN)
	@echo $(OP) $(MODE) $(ISA) $(RUNNER) passed
variants:
	+@set -e; for mode in release debug; do for isa in $(SUPPORTED); do \
	$(MAKE) MODE=$$mode ISA=$$isa test; done; done
debug release:
	+$(MAKE) MODE=$@ all
size: all
	size $(OBJECTS)
disasm: all
	objdump -dr $(OBJECTS)
clean:
	$(RM) -r build

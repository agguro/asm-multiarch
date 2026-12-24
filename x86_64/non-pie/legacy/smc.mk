AS = as
LD = ld
MODE ?= release
RUNNER ?= qemu-i386
DIR := build/$(MODE)
BIN := $(DIR)/$(PROGRAM)
FLAGS := --32 --fatal-warnings --noexecstack
ifeq ($(MODE),debug)
FLAGS += -g
else ifneq ($(MODE),release)
$(error Unsupported mode)
endif
.PHONY: all check test smoke test-all release debug disasm size clean
.DELETE_ON_ERROR:
all: $(BIN)
$(DIR)/main.o: main.s ../i386.inc $(EXTRA) Makefile ../smc.mk
	@mkdir -p $(@D)
	$(AS) $(FLAGS) -o $@ $<
$(BIN): $(DIR)/main.o
	$(LD) -m elf_i386 -no-pie -z noexecstack -o $@ $<
check: all
	python3 ../../../tools/style.py main.s ../i386.inc $(EXTRA)
	@readelf -hW $(BIN) | grep -q 'Class:.*ELF32'
	@readelf -hW $(BIN) | grep -q 'Type:.*EXEC'
	@readelf -lW $(BIN) | grep -q 'GNU_STACK.* RW '
	@! readelf -lW $(BIN) | grep -Eq 'INTERP|RWE'
	@objdump -dr $(BIN) >/dev/null
test smoke: check
	timeout 4 $(RUNNER) $(BIN) >$(DIR)/actual
	cmp expected.txt $(DIR)/actual
	@echo $(PROGRAM) $(MODE) passed
test-all:
	+$(MAKE) MODE=release test
	+$(MAKE) MODE=debug test
debug release:
	+$(MAKE) MODE=$@ all
disasm: all
	objdump -dr $(BIN)
size: all
	size $(BIN)
clean:
	$(RM) -r build

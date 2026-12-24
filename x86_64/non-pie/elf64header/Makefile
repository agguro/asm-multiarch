AS = as
LD = ld
CONFIG ?= shared
MODE ?= release
DIR := build/$(MODE)/$(CONFIG)
BIN := $(DIR)/elf64header
FLAGS := --64 --fatal-warnings --noexecstack
ifeq ($(CONFIG),separate)
FLAGS += --defsym separate=1
else ifneq ($(CONFIG),shared)
$(error CONFIG must be shared or separate)
endif
ifeq ($(MODE),debug)
FLAGS += -g
else ifneq ($(MODE),release)
$(error MODE must be debug or release)
endif
.PHONY: all check test test-all variants debug release dump clean
.DELETE_ON_ERROR:
all: $(BIN)
$(DIR)/main.o: main.s Makefile
	@mkdir -p $(@D)
	$(AS) $(FLAGS) -al=$(DIR)/main.lst -o $@ $<
$(BIN): $(DIR)/main.o
	$(LD) -m elf_x86_64 -no-pie --oformat binary -Ttext=0x400000 -o $@ $<
	chmod +x $@
check: all
	python3 ../../tools/style.py main.s
	readelf -hW -lW $(BIN) >$(DIR)/headers.txt
	objdump -D -b binary -m i386:x86-64 --adjust-vma=0x400000 --start-address=0x400078 $(BIN) >$(DIR)/disassembly.txt
	python3 test.py $(BIN)
test: check
	timeout 2 python3 test.py $(BIN) run
dump: check
	od -Ax -tx1z -v $(BIN) >$(DIR)/image.dump
debug release:
	+$(MAKE) MODE=$@ all
test-all:
	+$(MAKE) MODE=release test dump
	+$(MAKE) MODE=debug test dump
variants:
	+$(MAKE) CONFIG=shared test-all
	+$(MAKE) CONFIG=separate test-all
clean:
	$(RM) -r build

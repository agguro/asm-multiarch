CROSS ?= riscv64-linux-gnu-
AS = $(CROSS)as
LD = $(CROSS)ld
CONFIG ?= shared
MODE ?= release
DIR := build/$(MODE)/$(CONFIG)
BIN := $(DIR)/elf64header
FLAGS := -march=rv64gc -mabi=lp64d -mno-relax -I ../../include --fatal-warnings --noexecstack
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
.PHONY: all check test both test-all variants debug release dump clean
.DELETE_ON_ERROR:
all: $(BIN)
$(DIR)/main.o: main.s Makefile ../../include/linux.inc
	@mkdir -p $(@D)
	$(AS) $(FLAGS) -al=$(DIR)/main.lst -o $@ $<
$(BIN): $(DIR)/main.o
	$(LD) -m elf64lriscv --no-relax -no-pie -Ttext=0x400000 -o $(DIR)/linked.elf $<
	$(CROSS)objcopy -O binary -j .text $(DIR)/linked.elf $@
	chmod +x $@
check: all
	$(CROSS)readelf -hW -lW $(BIN) >$(DIR)/headers.txt
	$(CROSS)objdump -D -b binary -m riscv:rv64 --adjust-vma=0x400000 --start-address=0x400078 $(BIN) >$(DIR)/disassembly.txt
	python3 test.py $(BIN)
test: check
	timeout 2 python3 test.py $(BIN) run
dump: check
	od -Ax -tx1z -v $(BIN) >$(DIR)/image.dump
debug release:
	+$(MAKE) MODE=$@ all
both:
	+$(MAKE) MODE=release test dump
	+$(MAKE) MODE=debug test dump
variants test-all:
	+$(MAKE) CONFIG=shared both
	+$(MAKE) CONFIG=separate both
clean:
	$(RM) -r build

PROGRAM := extxterm
CONFIG ?= start
CONFIGS := start main fixed
ifneq ($(CONFIG),start)
EXTRA := start_main.s
OPTIONS := --defsym use_main=1
vpath start_main.s ../../../lib/system
endif
ifeq ($(CONFIG),fixed)
PROGRAM := extxterm-pie
else ifeq ($(filter $(CONFIG),start main),)
$(error select start, main or fixed)
endif
include ../fork.mk
ifeq ($(CONFIG),fixed)
# Keep the historical fixed link separate from the common PIE rule.
BIN := $(OUT)/extxterm
$(BIN): $(OBJECTS)
	$(CROSS)ld --no-relax -no-pie -z noexecstack -z defs -o $@ $^
.PHONY: fixed-check
all check: fixed-check
fixed-check: $(BIN)
	$(CROSS)readelf -Whldr $< >$(OUT)/headers.fixed
	grep -q 'Machine:.*RISC-V' $(OUT)/headers.fixed
	grep -q 'Type:.*EXEC' $(OUT)/headers.fixed
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers.fixed
	! grep -Eq 'INTERP|NEEDED|R_RISCV_' $(OUT)/headers.fixed
endif
.PHONY: pristine
pristine: clean

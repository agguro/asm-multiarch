KIND := avx512
include ../arrays.mk

SDE ?= /opt/sde/sde64
.PHONY: test-sde test-sde-all
test-sde: $(DIR)/kernel.so check
	timeout 120 $(SDE) -skx -- python3 -E ../arrays.py $(BIN) $(KIND) --sde-skx
test-sde-all:
	+$(MAKE) MODE=release test-sde
	+$(MAKE) MODE=debug test-sde

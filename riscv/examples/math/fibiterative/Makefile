LONG := fibiterative
SHORT := fibonacci
include ../timed.mk

.PHONY: borrow
$(OUT)/clock_probe: $(OUT)/clock_probe.o $(OUT)/decimal.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
borrow: $(OUT)/clock_probe
	python3 -BE borrow.py $(QEMU) $(SYSROOT) $<
test: borrow

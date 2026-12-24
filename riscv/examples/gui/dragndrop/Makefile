PROGRAM := dragndrop
ASSETS := drag.inc
include ../../../common/gtk_window.mk
$(OUT)/probe: probe.s drag.inc Makefile $(ROOT)/include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include $(if $(filter debug,$(BUILD_MODE)),-g) -o $@.o $<
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $@.o
.PHONY: callback
callback: $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
	timeout 5 $(QEMU) -L $(SYSROOT) $<
	@echo "Synthetic drag callback passed"
check: callback

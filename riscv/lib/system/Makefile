ROOT := ../..
PROGRAM := entry
SOURCES := start_main.s entry.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
.PHONY: entry-test test smoke test-all
entry-test: test-all
test smoke: check
	@rc=0; env -i K=V $(RUN) $(BIN) A B || rc=$$?; test $$rc = 37
	@rc=0; env -i K=W $(RUN) $(BIN) A B || rc=$$?; test $$rc = 1
	@rc=0; env -i K=V $(RUN) $(BIN) A || rc=$$?; test $$rc = 1

LIBRARY := system
MODULES := $(addprefix $(OUT)/,ftok.o pagesize.o sleep.o)
include $(ROOT)/common/module.mk
vpath install_signal.s ../ipc
vpath write_span.s ../io
$(OUT)/probe: $(OUT)/probe.o $(OUT)/install_signal.o $(OUT)/write_span.o $(OUT)/system.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: system-check
check: system-check
system-check: $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
test smoke: system-test
.PHONY: system-test
system-test: system-check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(OUT)/probe

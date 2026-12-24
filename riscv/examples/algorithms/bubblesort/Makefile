ROOT := ../../..
PROGRAM := bubblesort
SOURCES := bubblesort.s sort.s write_span.s
vpath write_span.s $(ROOT)/lib/io
INCLUDES := $(ROOT)/include/linux.inc
OPTIMIZE_STEP ?= 0
DATA ?= mixed
ifneq ($(words $(OPTIMIZE_STEP) $(DATA)),2)
$(error specify one step and one dataset)
endif
ifeq ($(filter 0 1 2,$(OPTIMIZE_STEP)),)
$(error OPTIMIZE_STEP must be 0, 1 or 2)
endif
ifeq ($(filter mixed descending,$(DATA)),)
$(error DATA must be mixed or descending)
endif
VARIANT := $(DATA)/step$(OPTIMIZE_STEP)
DEFINES := --defsym STEP=$(OPTIMIZE_STEP) --defsym DESCENDING=$(if $(filter descending,$(DATA)),1,0)
include $(ROOT)/common/program.mk

.PHONY: optimize0 optimize1 optimize2 test smoke test-all
optimize0 optimize1 optimize2:
	$(MAKE) OPTIMIZE_STEP=$(@:optimize%=%) all
$(OUT)/probe: $(OUT)/probe.o $(OUT)/sort.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
smoke: check
	$(RUN) $(BIN) >/dev/null
test: check $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/probe
	python3 -BE test.py $(OUT) $(OPTIMIZE_STEP) $(DATA) $(QEMU) $(SYSROOT)
test-all:
	@set -e; for mode in release debug; do for data in mixed descending; do \
	    for step in 0 1 2 0; do \
	        $(MAKE) BUILD_MODE=$$mode DATA=$$data OPTIMIZE_STEP=$$step test; \
	    done; done; done

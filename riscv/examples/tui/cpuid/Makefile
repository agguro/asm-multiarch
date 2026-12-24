PROGRAM := cpuid
include ../input.mk

$(OUT)/missing.o: main.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include $(MODE_FLAGS) --defsym ARCHIVE=$(ARCHIVE) --defsym MASK_CPUID=1 -o $@ $<
$(OUT)/missing: $(OUT)/missing.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
$(BIN).stripped: $(BIN)
	$(CROSS)strip -o $@ $<
ifeq ($(BUILD_MODE),release)
all check: $(BIN).stripped
endif
test smoke: $(OUT)/missing

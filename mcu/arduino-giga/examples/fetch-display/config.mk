# fetch-display: dual-core capture by default; M7-only remains optional.
ifeq ($(TEST),capture)
CAPTURE_READ ?= 32
ifneq ($(words $(CAPTURE_READ)),1)
$(error CAPTURE_READ must be 8, 16 or 32)
endif
ifeq ($(filter 8 16 32,$(CAPTURE_READ)),)
$(error CAPTURE_READ must be 8, 16 or 32)
endif
# 32-bit SDRAM loads passed the hardware comparison; byte loads failed.
# Separate output paths prevent stale M4 objects when changing read width.
CAPTURE_PROTOCOL ?= 2
ifeq ($(CAPTURE_PROTOCOL),1)
BUILD := $(BUILD_ROOT)/capture-$(CAPTURE_READ)
M7_SRC := $(filter-out src/capture.gfb2.m7.s,$(M7_SRC))
else ifeq ($(CAPTURE_PROTOCOL),2)
BUILD := $(BUILD_ROOT)/capture-$(CAPTURE_READ)-gfb2
M7_SRC := $(filter-out src/capture.m7.s,$(M7_SRC))
else
$(error CAPTURE_PROTOCOL must be 1 or 2)
endif
DEFAULT_CORES := m7 m4
M7_ASFLAGS += --defsym LOGO_CAPTURE=1
M4_ASFLAGS += --defsym LOGO_CAPTURE=1 --defsym CAPTURE_READ_BITS=$(CAPTURE_READ)
M4_LINKER := linker/m4-capture.ld
.PHONY: check-shared-ram
check: check-shared-ram
check-shared-ram: $(BUILD)/m7.elf
	bash scripts/check-shared-ram.sh "$(OBJDUMP)" "$<"
upload-m7 upload-m4: check-shared-ram
else ifeq ($(TEST),m7)
DEFAULT_CORES := m7
M7_SRC := $(filter-out src/boot.m7.s src/capture.m7.s src/capture.gfb2.m7.s,$(M7_SRC))
else
$(error fetch-display supports TEST=m7 or TEST=capture only)
endif
CROSS := $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-
GIGA_LIBDIR ?= $(abspath ../../lib)

# Cortex-M7 runtime
M7_STARTUP :=
M7_LIBDIR := $(GIGA_LIBDIR)/m7
M7_LINKER := $(M7_LIBDIR)/linker_script.ld
M7_LINK = $(CROSS)g++
M7_LDFLAGS := -L$(BUILD) -Wl,--gc-sections -w -Wl,--as-needed @$(M7_LIBDIR)/ldflags.txt --specs=nosys.specs
M7_MAP_FLAG = -Wl,-Map,$(BUILD)/m7.map

M7_OBJECT_LIST := $(M7_LIBDIR)/link-objects.txt
M7_DISPLAY_OBJECTS := $(addprefix $(M7_LIBDIR)/,$(file <$(M7_OBJECT_LIST)))
M7_ARCHIVES := $(M7_LIBDIR)/core.a $(M7_LIBDIR)/libmbed.a
M7_LIB_DEPS := $(M7_DISPLAY_OBJECTS) $(M7_ARCHIVES)
M7_EXTRA_DEPS := $(M7_LIBDIR)/ldflags.txt $(M7_OBJECT_LIST)
M7_LIBS := $(M7_DISPLAY_OBJECTS) \
    -Wl,--whole-archive $(M7_ARCHIVES) -Wl,--no-whole-archive \
    -Wl,--start-group -lstdc++ -lsupc++ -lm -lc -lgcc -lnosys -Wl,--end-group


# M4 owns rendering; M7 initializes the display and transports commands.
BUILD := $(BUILD_ROOT)/m4-draw
DEFAULT_CORES := m7 m4
M4_LINKER := linker/m4-capture.ld
.PHONY: check-shared-ram
check: check-shared-ram
check-shared-ram: $(BUILD)/m7.elf
	bash scripts/check-shared-ram.sh "$(OBJDUMP)" "$<"
upload-m7 upload-m4: check-shared-ram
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



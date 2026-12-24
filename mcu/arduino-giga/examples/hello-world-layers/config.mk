# ============================================================
# hello-world-layers: M7 Mbed display initialization,
# M4 bare-metal pixel writer. Use make / make check / make flash-run.
# Do not pass TEST=m7 or TEST=m4 for this project.
# ============================================================
ifneq ($(TEST),bare)
$(error hello-world-layers uses make without TEST=...)
endif

BUILD := $(BUILD_ROOT)/layers
DEFAULT_CORES := m7 m4
CROSS := $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-

# Cortex-M7 runtime
M7_STARTUP :=
GIGA_LIBDIR ?= $(abspath ../../lib)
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

# M4 deliberately keeps the default bare-metal startup and linker.
# No M4 Mbed runtime, display libraries, or clock override.
# Ensure M7 runtime sections do not occupy D2 RAM used by M4.

# Preserve the existing flash/check targets; add a conservative D2 RAM check.
.PHONY: check-shared-ram
check: check-shared-ram
check-shared-ram: $(BUILD)/m7.elf
	bash scripts/check-shared-ram.sh "$(OBJDUMP)" "$<"
upload-m7 upload-m4: check-shared-ram

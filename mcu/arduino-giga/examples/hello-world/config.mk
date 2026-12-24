# ============================================================
# GIGA application profiles
# TEST=bare : generic standalone template, main() + own startup
# TEST=m7   : M7 display test (src/m7.s defines setup/loop)
# TEST=m4   : M7 starts M4; M4 display test (both setup/loop)
#
# Libraries must be imported with ./configure.sh.
# The list of loose link inputs is obtained independently for
# each core from its own link-objects.txt in original order.
# ============================================================

ifneq ($(TEST),bare)

# Use the Arduino GCC toolchain matching the 4.6.0 catalog.
# May be overridden with make CROSS=/path/arm-none-eabi-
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

# Cortex-M4 runtime (no M7 object files or libraries).
M4_STARTUP :=
M4_LIBDIR := $(GIGA_LIBDIR)/m4
M4_LINKER := $(M4_LIBDIR)/linker_script.ld
M4_LINK = $(CROSS)g++
M4_LDFLAGS := -L$(BUILD) -Wl,--gc-sections -w -Wl,--as-needed @$(M4_LIBDIR)/ldflags.txt --specs=nosys.specs
M4_MAP_FLAG = -Wl,-Map,$(BUILD)/m4.map

M4_OBJECT_LIST := $(M4_LIBDIR)/link-objects.txt
M4_DISPLAY_OBJECTS := $(addprefix $(M4_LIBDIR)/,$(file <$(M4_OBJECT_LIST)))
M4_ARCHIVES := $(M4_LIBDIR)/core.a $(M4_LIBDIR)/libmbed.a
M4_LIB_DEPS := $(M4_DISPLAY_OBJECTS) $(M4_ARCHIVES)
M4_EXTRA_DEPS := $(M4_LIBDIR)/ldflags.txt $(M4_OBJECT_LIST)
M4_LIBS := $(M4_DISPLAY_OBJECTS) \
    -Wl,--whole-archive $(M4_ARCHIVES) -Wl,--no-whole-archive \
    -Wl,--start-group -lstdc++ -lsupc++ -lm -lc -lgcc -lnosys -Wl,--end-group

ifeq ($(TEST),m4)
# src/m7.s uses this flag to select its boot-only setup().
M7_ASFLAGS += --defsym BOOT_M4_ONLY=1
endif

endif

# ============================================================
# Arduino GIGA - GNU-as USB mouse cursor / M4 display
# ============================================================
SHELL := /bin/bash
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

CROSS ?= $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-
CLI ?= arduino-cli
FQBN ?= arduino:mbed_giga:giga:target_core=cm7,split=50_50
DRAW := ../m4-draw
BUILD := build
HOST_SOURCE := $(abspath ../usb-keyboard/build/USBHostGiga)
HOST := $(abspath build/library/USBHostGiga)
STAGE := $(abspath $(BUILD)/sketch/usb-mouse-display)
M7_BUILD := $(abspath $(BUILD)/mouse-firmware)
M7_ELF := $(M7_BUILD)/usb-mouse-display.ino.elf
M7_BIN := $(M7_BUILD)/usb-mouse-display.ino.bin
M4_FLAGS := -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=softfp
INCLUDES := include/mouse.inc $(wildcard $(DRAW)/include/*.inc)
M4_OBJ := $(BUILD)/startup.m4.o $(BUILD)/m4.o $(BUILD)/draw-core.o $(BUILD)/primitives.m4.o
DFU_UTIL ?= dfu-util
PORT ?=
SERIAL ?=
BACKUPS ?= backups
DFU = env DFU_UTIL="$(DFU_UTIL)" PORT="$(PORT)" SERIAL="$(SERIAL)" BACKUPS="$(BACKUPS)" bash "$(DRAW)/scripts/dfu.sh"

.PHONY: all stage check test m7 m4 backup download-m7 download-m4 flash-run clean
all: m7 m4
m7: stage
	$(MAKE) -C ../usb-keyboard deps
	python3 scripts/prepare_mouse_lib.py "$(HOST_SOURCE)" "$(HOST)"
	"$(CLI)" compile --fqbn "$(FQBN)" --library "$(HOST)" --build-path "$(M7_BUILD)" "$(STAGE)"
m4: $(BUILD)/m4.bin

# Inline GAS includes before Arduino stages the .S sources.
stage:
	@mkdir -p "$(STAGE)"
	cp usb-mouse-display.ino mouse.cpp "$(STAGE)/"
	@for name in m7; do \
	    cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" "$(DRAW)/include/draw.inc" include/mouse.inc > "$(STAGE)/$$name.S"; \
	    sed '/^\.include "/d' "src/$$name.s" >> "$(STAGE)/$$name.S"; \
	done
	cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" > "$(STAGE)/boot_m4.S"
	sed '/^\.include "/d' "$(DRAW)/src/boot.m7.s" >> "$(STAGE)/boot_m4.S"

$(BUILD)/startup.m4.o: $(DRAW)/src/common/startup.s Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -o "$@" "$<"

$(BUILD)/m4.o: src/m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(DRAW)" -o "$@" "$<"

# Reuse the original draw implementation, but not its command-loop entry.
$(BUILD)/draw-core.o: $(DRAW)/src/m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(DRAW)" -o "$(BUILD)/draw-original.o" "$<"
	"$(CROSS)objcopy" --redefine-sym main=draw_console_main "$(BUILD)/draw-original.o" "$@"

$(BUILD)/primitives.m4.o: $(DRAW)/src/primitives.m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(DRAW)" -o "$@" "$<"

$(BUILD)/m4.elf: $(M4_OBJ) linker/m4.ld $(DRAW)/linker/sections.ld Makefile
	"$(CROSS)ld" --gc-sections -T linker/m4.ld -Map "$(BUILD)/m4.map" -o "$@" $(M4_OBJ)

$(BUILD)/%.bin: $(BUILD)/%.elf
	"$(CROSS)objcopy" -O binary "$<" "$@"

check: all
	bash "$(DRAW)/scripts/check-image.sh" "$(CROSS)objdump" "$(CROSS)objcopy" m7 "$(M7_ELF)" "$(M7_BIN)"
	bash "$(DRAW)/scripts/check-image.sh" "$(CROSS)objdump" "$(CROSS)objcopy" m4 "$(BUILD)/m4.elf" "$(BUILD)/m4.bin"
	bash "$(DRAW)/scripts/check-shared-ram.sh" "$(CROSS)objdump" "$(M7_ELF)"
	"$(CROSS)nm" -n "$(M7_ELF)" | grep -w mouse_event

download-m7:
	$(DFU) read-m7

download-m4:
	$(DFU) read-m4

backup:
	$(DFU) read-all

flash-run: check
	RESET_AFTER_FLASH=1 $(DFU) write-both "$(M7_BIN)" "$(BUILD)/m4.bin"

test:
	python3 scripts/test_mouse.py

clean:
	rm -rf "$(BUILD)"

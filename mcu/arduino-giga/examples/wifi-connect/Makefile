# ============================================================
# Arduino GIGA - GNU-as Wi-Fi station / M4 status display
# ============================================================
SHELL := /bin/bash
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

CROSS ?= $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-
CLI ?= arduino-cli
FQBN ?= arduino:mbed_giga:giga:target_core=cm7,split=50_50
DRAW := ../m4-draw
BUILD := build
WIFI_CONFIG ?= $(HOME)/.config/asm-arduino-giga/wifi-config.h
STAGE := $(abspath $(BUILD)/sketch/wifi-connect)
M7_BUILD := $(abspath $(BUILD)/wifi-firmware)
M7_ELF := $(M7_BUILD)/wifi-connect.ino.elf
M7_BIN := $(M7_BUILD)/wifi-connect.ino.bin
M4_FLAGS := -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=softfp
DRAW_INC := $(BUILD)/relocated/include/draw.inc
INCLUDES := include/wifi.inc $(DRAW_INC) $(wildcard $(DRAW)/include/*.inc)
M4_OBJ := $(BUILD)/startup.m4.o $(BUILD)/m4.o $(BUILD)/draw-core.o $(BUILD)/primitives.m4.o
DFU_UTIL ?= dfu-util
PORT ?=
SERIAL ?=
BACKUPS ?= backups
DFU = env DFU_UTIL="$(DFU_UTIL)" PORT="$(PORT)" SERIAL="$(SERIAL)" BACKUPS="$(BACKUPS)" bash "$(DRAW)/scripts/dfu.sh"

.PHONY: all configure stage check test m7 m4 backup download-m7 download-m4 flash-run clean
all: m7 m4
m7: stage
	umask 077; "$(CLI)" compile --fqbn "$(FQBN)" --build-path "$(M7_BUILD)" "$(STAGE)"
m4: $(BUILD)/m4.bin

# Inline GAS includes before Arduino stages the .S sources.
configure:
	python3 scripts/configure.py "$(WIFI_CONFIG)"

stage: $(DRAW_INC)
	@test -f "$(WIFI_CONFIG)" || { echo "Run make configure first."; exit 1; }
	@umask 077; mkdir -p "$(STAGE)"
	@chmod 700 "$(BUILD)" "$(STAGE)"
	@install -m 600 "$(WIFI_CONFIG)" "$(STAGE)/wifi-config.h"
	cp wifi-connect.ino wifi.cpp "$(STAGE)/"
	@for name in m7; do \
	    cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" "$(DRAW_INC)" include/wifi.inc > "$(STAGE)/$$name.S"; \
	    sed '/^\.include "/d' "src/$$name.s" >> "$(STAGE)/$$name.S"; \
	done
	cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" > "$(STAGE)/boot_m4.S"
	sed '/^\.include "/d' "$(DRAW)/src/boot.m7.s" >> "$(STAGE)/boot_m4.S"

# Redirect the existing rasterizer's mailbox without changing other examples.
$(DRAW_INC): $(DRAW)/include/draw.inc include/wifi.inc scripts/relocate_draw.py Makefile
	@mkdir -p "$(@D)"
	python3 scripts/relocate_draw.py "$<" include/wifi.inc "$@"

$(BUILD)/startup.m4.o: $(DRAW)/src/common/startup.s Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -o "$@" "$<"

$(BUILD)/m4.o: src/m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(BUILD)/relocated" -I "$(DRAW)" -o "$@" "$<"

# Reuse the original draw implementation, but not its command-loop entry.
$(BUILD)/draw-core.o: $(DRAW)/src/m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(BUILD)/relocated" -I "$(DRAW)" -o "$(BUILD)/draw-original.o" "$<"
	"$(CROSS)objcopy" --redefine-sym main=draw_console_main "$(BUILD)/draw-original.o" "$@"

$(BUILD)/primitives.m4.o: $(DRAW)/src/primitives.m4.s $(INCLUDES) Makefile
	@mkdir -p "$(@D)"
	"$(CROSS)as" $(M4_FLAGS) -I "$(BUILD)/relocated" -I "$(DRAW)" -o "$@" "$<"

$(BUILD)/m4.elf: $(M4_OBJ) linker/m4.ld $(DRAW)/linker/sections.ld Makefile
	"$(CROSS)ld" --gc-sections -T linker/m4.ld -Map "$(BUILD)/m4.map" -o "$@" $(M4_OBJ)

$(BUILD)/%.bin: $(BUILD)/%.elf
	"$(CROSS)objcopy" -O binary "$<" "$@"

check: all
	bash "$(DRAW)/scripts/check-image.sh" "$(CROSS)objdump" "$(CROSS)objcopy" m7 "$(M7_ELF)" "$(M7_BIN)"
	bash "$(DRAW)/scripts/check-image.sh" "$(CROSS)objdump" "$(CROSS)objcopy" m4 "$(BUILD)/m4.elf" "$(BUILD)/m4.bin"
	python3 scripts/check_ram.py "$(CROSS)objdump" "$(CROSS)nm" "$(M7_ELF)" "$(BUILD)/m4.elf" "$(BUILD)/m4.bin"
	@"$(CROSS)nm" "$(BUILD)/draw-core.o" | grep -E '^38000000 [aA] DRAW_MAILBOX$$'
	@"$(CROSS)nm" "$(BUILD)/primitives.m4.o" | grep -E '^38000000 [aA] DRAW_MAILBOX$$'
	"$(CROSS)nm" -n "$(M7_ELF)" | grep -w wifi_publish

download-m7:
	umask 077; $(DFU) read-m7

download-m4:
	umask 077; $(DFU) read-m4

backup:
	umask 077; $(DFU) read-all

flash-run: check
	umask 077; RESET_AFTER_FLASH=1 $(DFU) write-both "$(M7_BIN)" "$(BUILD)/m4.bin"

test:
	python3 scripts/test_wifi.py

clean:
	rm -rf "$(BUILD)"

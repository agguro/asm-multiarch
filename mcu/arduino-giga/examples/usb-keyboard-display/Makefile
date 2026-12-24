# Standalone M7 keyboard text display, reusing installed m4-draw firmware.
SHELL := /bin/bash
.DEFAULT_GOAL := build
CLI ?= arduino-cli
FQBN ?= arduino:mbed_giga:giga:target_core=cm7,split=50_50
CROSS ?= $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-
HOST := $(abspath ../usb-keyboard/build/USBHostGiga)
DRAW := ../m4-draw
STAGE := $(abspath build/sketch/usb-keyboard-display)
BUILD := $(abspath build/firmware)
ELF := $(BUILD)/usb-keyboard-display.ino.elf
BIN := $(BUILD)/usb-keyboard-display.ino.bin
DFU := $(DRAW)/scripts/dfu.sh
CHECK := $(DRAW)/scripts/check-image.sh
PORT ?=
SERIAL ?=
DFU_UTIL ?= dfu-util
BACKUPS ?= backups
CXX ?= g++

.PHONY: build stage check backup flash-run test clean
stage:
	@mkdir -p "$(STAGE)"
	cp usb-keyboard-display.ino terminal.cpp "$(STAGE)/"
	cp ../usb-keyboard/azerty.S "$(STAGE)/"
	# Inline the original GNU-as includes before Arduino CLI stages the sources.
	cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" "$(DRAW)/include/draw.inc" > "$(STAGE)/display_link.S"
	sed '/^#include "/d' display_link.S >> "$(STAGE)/display_link.S"
	cat "$(DRAW)/include/cortex.m7.inc" "$(DRAW)/include/stm32h747.inc" > "$(STAGE)/boot_m4.S"
	sed '/^\.include "/d' "$(DRAW)/src/boot.m7.s" >> "$(STAGE)/boot_m4.S"

build: stage
	$(MAKE) -C ../usb-keyboard deps
	"$(CLI)" compile --fqbn "$(FQBN)" --library "$(HOST)" --build-path "$(BUILD)" "$(STAGE)"

check: build
	bash "$(CHECK)" "$(CROSS)objdump" "$(CROSS)objcopy" m7 "$(ELF)" "$(BIN)"
	bash "$(DRAW)/scripts/check-shared-ram.sh" "$(CROSS)objdump" "$(ELF)"

backup:
	env PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_UTIL="$(DFU_UTIL)" BACKUPS="$(BACKUPS)" bash "$(DFU)" read-m7

flash-run: check
	env PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_UTIL="$(DFU_UTIL)" BACKUPS="$(BACKUPS)" RESET_AFTER_FLASH=1 bash "$(DFU)" write-m7 "$(BIN)"

test:
	@mkdir -p build
	$(CXX) -std=c++11 -Wall -Wextra -Werror -I tests tests/test_console.cpp -o build/test_console
	build/test_console > build/test_commands.txt
	PYTHONPATH="$(DRAW)/scripts" python3 -c 'from pathlib import Path; from test_model import parse; a=Path("build/test_commands.txt").read_text().splitlines(); [parse(c) for c in a]; print("PASS:",len(a),"M4 commands; wrap, scroll, accents, backspace, tab and literal text")'

clean:
	rm -rf build

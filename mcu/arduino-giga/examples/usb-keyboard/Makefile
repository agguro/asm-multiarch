# Arduino GIGA USB-A host probe, M7 only.
SHELL := /bin/bash
.DEFAULT_GOAL := build
CLI ?= arduino-cli
FQBN ?= arduino:mbed_giga:giga:target_core=cm7,split=50_50
CROSS ?= $(HOME)/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-
HOST_URL := https://github.com/arduino-libraries/USBHostGiga.git
HOST_REV := 67f538de2a53f89199474b1f15ac9811a40f2d0e
HOST_DIR := $(abspath build/USBHostGiga)
BUILD := $(abspath build/firmware)
ELF := $(BUILD)/usb-keyboard.ino.elf
BIN := $(BUILD)/usb-keyboard.ino.bin
DFU := ../m4-draw/scripts/dfu.sh
CHECK := ../m4-draw/scripts/check-image.sh
PORT ?=
SERIAL ?=
DFU_UTIL ?= dfu-util
BACKUPS ?= backups

.PHONY: build deps check backup flash-run test clean
deps:
	@mkdir -p build
	@if [[ ! -d "$(HOST_DIR)/.git" ]]; then git clone "$(HOST_URL)" "$(HOST_DIR)"; fi
	@git -C "$(HOST_DIR)" checkout --detach "$(HOST_REV)"

build: deps
	"$(CLI)" compile --fqbn "$(FQBN)" --library "$(HOST_DIR)" --build-path "$(BUILD)" .

check: build
	bash "$(CHECK)" "$(CROSS)objdump" "$(CROSS)objcopy" m7 "$(ELF)" "$(BIN)"

backup:
	env PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_UTIL="$(DFU_UTIL)" BACKUPS="$(BACKUPS)" bash "$(DFU)" read-m7

flash-run: check
	env PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_UTIL="$(DFU_UTIL)" BACKUPS="$(BACKUPS)" RESET_AFTER_FLASH=1 bash "$(DFU)" write-m7 "$(BIN)"

test:
	python3 test_keymap.py

clean:
	rm -rf build/firmware

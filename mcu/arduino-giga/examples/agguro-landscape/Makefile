# SPDX-License-Identifier: Apache-2.0
# Generated Arduino GIGA R1 / Display Shield application (Cortex-M7 only).
SHELL := /bin/bash
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

TEST := m7
BUILD := build/m7
BACKUPS ?= backups
PORT ?=
SERIAL ?=
DFU_UTIL ?= dfu-util
DFU_TIMEOUT ?= 15
RESET_AFTER_FLASH ?= 0
M7_ASFLAGS := -mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=softfp

include config.mk

AS      = $(CROSS)as
OBJCOPY = $(CROSS)objcopy
OBJDUMP = $(CROSS)objdump
READELF = $(CROSS)readelf
SIZE    = $(CROSS)size
NM      = $(CROSS)nm
M7_SCRIPT_FLAG = -T $(M7_LINKER)
M7_OBJ := $(BUILD)/m7.o
M7_ELF := $(BUILD)/m7.elf
M7_BIN := $(BUILD)/m7.bin

DFU = env DFU_UTIL="$(DFU_UTIL)" PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_TIMEOUT="$(DFU_TIMEOUT)" BACKUPS="$(BACKUPS)" RESET_AFTER_FLASH="$(RESET_AFTER_FLASH)" bash scripts/dfu.sh

.PHONY: all m7 check check-m7 flash upload flash-m7 upload-m7 flash-run flash-m7-run \
        verify verify-m7 download download-m7 backup disasm info symbols \
        devices dfu enter-dfu reset setup udev clean help

all: m7
m7: $(M7_BIN)

$(M7_OBJ): src/m7.s include/cortex.m7.inc include/image.inc assets/image.bin Makefile config.mk
	@mkdir -p "$(@D)"
	"$(AS)" $(M7_ASFLAGS) -o "$@" "$<"

$(M7_ELF): $(M7_OBJ) $(M7_LINKER) $(M7_EXTRA_DEPS) $(M7_LIB_DEPS) Makefile config.mk
	"$(M7_LINK)" $(M7_LDFLAGS) $(M7_SCRIPT_FLAG) $(M7_MAP_FLAG) -o "$@" $(M7_OBJ) $(M7_LIBS)

$(M7_BIN): $(M7_ELF)
	"$(OBJCOPY)" -O binary "$<" "$@"

check: check-m7
check-m7: $(M7_BIN)
	bash scripts/check-image.sh "$(OBJDUMP)" "$(OBJCOPY)" m7 "$(M7_ELF)" "$(M7_BIN)"

# Never writes M4 or the bootloader; verify before leaving DFU.
flash upload flash-m7: upload-m7
upload-m7: check-m7
	$(DFU) write-m7 "$(M7_BIN)"
flash-run flash-m7-run: RESET_AFTER_FLASH = 1
flash-run flash-m7-run: upload-m7

verify: verify-m7
verify-m7: check-m7
	$(DFU) verify-m7 "$(M7_BIN)"
download backup:
	$(DFU) read-all
download-m7:
	$(DFU) read-m7
reset:
	$(DFU) reset
enter-dfu:
	$(DFU) enter
devices:
	lsusb -d 2341:
dfu:
	"$(DFU_UTIL)" -d 2341:0366 -l

disasm: $(M7_ELF)
	"$(OBJDUMP)" -d -C "$<" > "$(BUILD)/m7.disasm"
info: $(M7_ELF)
	"$(SIZE)" "$<"
	"$(READELF)" -h -l -A "$<"
symbols: $(M7_ELF)
	"$(NM)" -n -C "$<" > "$(BUILD)/m7.symbols"

setup:
	sudo apt install -y make binutils-arm-none-eabi gcc-arm-none-eabi dfu-util usbutils
udev:
	@printf '%s\n' \
	 'SUBSYSTEM=="usb", ATTR{idVendor}=="2341", ATTR{idProduct}=="0266", MODE="0660", GROUP="dialout"' \
	 'SUBSYSTEM=="usb", ATTR{idVendor}=="2341", ATTR{idProduct}=="0366", MODE="0660", GROUP="dialout"' \
	 | sudo tee /etc/udev/rules.d/99-arduino-giga.rules >/dev/null
	sudo usermod -aG dialout "$$(id -un)"
	sudo udevadm control --reload-rules
	sudo udevadm trigger --subsystem-match=usb
	sudo udevadm settle
	@echo "Log in again if dialout membership was changed."

clean:
	rm -rf -- build/
help:
	@printf '%s\n' \
	    'make             Build M7 firmware' \
	    'make check       Verify ELF, flash addresses and binary' \
	    'make flash       Write and verify M7; stay in DFU' \
	    'make flash-run   Write and verify M7; leave DFU' \
	    'make verify      Read back and compare the firmware' \
	    'make download    Back up flash' \
	    'make download-m7 Read the M7 partition' \
	    'make info / disasm / symbols   Inspect ELF' \
	    'make clean       Remove build/ only'

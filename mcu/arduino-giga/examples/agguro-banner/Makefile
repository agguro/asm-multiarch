# ============================================================
# Arduino GIGA R1 WiFi - GNU as dual-core template (STM32H747)
# ============================================================
SHELL := /bin/bash
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

# The system toolchain is sufficient for the bare-metal template.
# For the existing Arduino libraries: make CROSS=.../arm-none-eabi-
CROSS ?= arm-none-eabi-
AS      = $(CROSS)as
LD      = $(CROSS)ld
CXX     = $(CROSS)g++
OBJCOPY = $(CROSS)objcopy
OBJDUMP = $(CROSS)objdump
READELF = $(CROSS)readelf
SIZE    = $(CROSS)size
NM      = $(CROSS)nm

# Separate builds prevent stale objects when switching test profiles.
TEST ?= m7
ifneq ($(words $(TEST)),1)
$(error TEST must be bare, m7 or m4)
endif
ifeq ($(filter bare m7 m4,$(TEST)),)
$(error TEST must be bare, m7 or m4)
endif
BUILD_ROOT := build
BUILD := $(BUILD_ROOT)/$(TEST)

# Image source and host conversion options.
IMAGE ?= image.png
FORMAT ?= idx8
CROP ?= 1
MAX_WIDTH ?= 800
MAX_HEIGHT ?= 480
PYTHON ?= python3
IMAGE_BUILD := $(BUILD)/image
export IMAGE FORMAT CROP MAX_WIDTH MAX_HEIGHT
RESET_AFTER_FLASH ?= 0
ifeq ($(TEST),m7)
DEFAULT_CORES := m7
else
DEFAULT_CORES := m7 m4
endif
BACKUPS ?= backups
PORT ?=
SERIAL ?=
DFU_UTIL ?= dfu-util
DFU_TIMEOUT ?= 15

M7_ASFLAGS := -mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=softfp
M4_ASFLAGS := -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=softfp
M7_STARTUP := src/common/startup.s
M4_STARTUP := src/common/startup.s
COMMON_SRC := $(filter-out src/common/startup.s,$(wildcard src/common/*.s))

M7_SRC := src/m7.s $(wildcard src/*.m7.s)
M4_SRC := src/m4.s $(wildcard src/*.m4.s)
M7_LINKER := linker/m7.ld
M4_LINKER := linker/m4.ld
M7_LINK = $(LD)
M4_LINK = $(LD)
M7_LDFLAGS := --gc-sections
M4_LDFLAGS := --gc-sections
M7_SCRIPT_FLAG = -T $(M7_LINKER)
M4_SCRIPT_FLAG = -T $(M4_LINKER)
M7_MAP_FLAG = -Map $(BUILD)/m7.map
M4_MAP_FLAG = -Map $(BUILD)/m4.map
M7_LIBS :=
M4_LIBS :=
M7_LIB_DEPS :=
M4_LIB_DEPS :=
M7_EXTRA_DEPS := linker/sections.ld
M4_EXTRA_DEPS := linker/sections.ld

# Optional per-lab overrides for a precompiled Arduino/Mbed runtime.
-include config.mk
CONFIG := $(wildcard config.mk)
INCLUDES := $(sort $(wildcard include/*.inc include/*/*.inc))

M7_SOURCES := $(M7_SRC) $(M7_STARTUP) $(COMMON_SRC)
M4_SOURCES := $(M4_SRC) $(M4_STARTUP) $(COMMON_SRC)
M7_OBJ := $(patsubst src/%.s,$(BUILD)/%.m7.o,$(M7_SOURCES))
M4_OBJ := $(patsubst src/%.s,$(BUILD)/%.m4.o,$(M4_SOURCES))
# Main objects: build/m7.o, build/m4.o (no repeated suffix).
M7_OBJ := $(subst $(BUILD)/m7.m7.o,$(BUILD)/m7.o,$(M7_OBJ))
M4_OBJ := $(subst $(BUILD)/m4.m4.o,$(BUILD)/m4.o,$(M4_OBJ))
# Core-specific modules already have the suffix in the source filename.
M7_OBJ := $(subst .m7.m7.o,.m7.o,$(M7_OBJ))
M4_OBJ := $(subst .m4.m4.o,.m4.o,$(M4_OBJ))

M7_ELF := $(BUILD)/m7.elf
M4_ELF := $(BUILD)/m4.elf
M7_BIN := $(BUILD)/m7.bin
M4_BIN := $(BUILD)/m4.bin

# A single Bash DFU process selects and locks the device serial per action.
DFU = env DFU_UTIL="$(DFU_UTIL)" PORT="$(PORT)" SERIAL="$(SERIAL)" DFU_TIMEOUT="$(DFU_TIMEOUT)" BACKUPS="$(BACKUPS)" RESET_AFTER_FLASH="$(RESET_AFTER_FLASH)" bash scripts/dfu.sh

.PHONY: all m7 m4 check check-m7 check-m4 flash flash-m7 flash-m4 \
        upload upload-m7 upload-m4 download download-m7 download-m4 backup \
        verify verify-m7 verify-m4 disasm disasm-m7 disasm-m4 info info-m7 info-m4 \
        symbols devices dfu enter-dfu reset flash-run flash-m7-run flash-m4-run setup udev clean help

all: $(DEFAULT_CORES)
m7: $(M7_BIN)
m4: $(M4_BIN)

# ------------------------------------------------------------
# Assemble; common source is assembled separately for each CPU.
# ------------------------------------------------------------
$(BUILD)/m7.o: src/m7.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M7_ASFLAGS) -I "$(IMAGE_BUILD)" -o "$@" "$<"

$(BUILD)/m4.o: src/m4.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M4_ASFLAGS) -o "$@" "$<"

$(BUILD)/%.m7.o: src/%.m7.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M7_ASFLAGS) -o "$@" "$<"

$(BUILD)/%.m4.o: src/%.m4.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M4_ASFLAGS) -o "$@" "$<"

$(BUILD)/common/%.m7.o: src/common/%.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M7_ASFLAGS) -o "$@" "$<"

$(BUILD)/common/%.m4.o: src/common/%.s $(INCLUDES) Makefile $(CONFIG)
	@mkdir -p "$(@D)"
	"$(AS)" $(M4_ASFLAGS) -o "$@" "$<"

# ------------------------------------------------------------
# Link and produce raw binary.
# ------------------------------------------------------------
$(M7_ELF): $(M7_OBJ) $(M7_LINKER) $(M7_EXTRA_DEPS) $(M7_LIB_DEPS) Makefile $(CONFIG)
	"$(M7_LINK)" $(M7_LDFLAGS) $(M7_SCRIPT_FLAG) $(M7_MAP_FLAG) -o "$@" $(M7_OBJ) $(M7_LIBS)

$(M4_ELF): $(M4_OBJ) $(M4_LINKER) $(M4_EXTRA_DEPS) $(M4_LIB_DEPS) Makefile $(CONFIG)
	"$(M4_LINK)" $(M4_LDFLAGS) $(M4_SCRIPT_FLAG) $(M4_MAP_FLAG) -o "$@" $(M4_OBJ) $(M4_LIBS)

$(BUILD)/%.bin: $(BUILD)/%.elf
	"$(OBJCOPY)" -O binary "$<" "$@"

# Check actual linked flash addresses as well as binary size and vectors.
check: $(addprefix check-,$(DEFAULT_CORES))
check-m7: $(M7_BIN)
	bash scripts/check-image.sh "$(OBJDUMP)" "$(OBJCOPY)" m7 "$(M7_ELF)" "$(M7_BIN)"
check-m4: $(M4_BIN)
	bash scripts/check-image.sh "$(OBJDUMP)" "$(OBJCOPY)" m4 "$(M4_ELF)" "$(M4_BIN)"

# ------------------------------------------------------------
# Flash / read back. No erase of the bootloader or external flash.
# ------------------------------------------------------------
flash: upload
ifeq ($(TEST),m7)
upload: upload-m7
else
upload: check
	$(DFU) write-both "$(M7_BIN)" "$(M4_BIN)"
endif
flash-m7: upload-m7
upload-m7: check-m7
	$(DFU) write-m7 "$(M7_BIN)"
flash-m4: upload-m4
upload-m4: check-m4
	$(DFU) write-m4 "$(M4_BIN)"

# Leave DFU only after all read-back comparisons have succeeded.
# Reset happens in the same DFU script invocation / serial selection.
flash-run: RESET_AFTER_FLASH = 1
flash-run: flash
flash-m7-run: RESET_AFTER_FLASH = 1
flash-m7-run: flash-m7
flash-m4-run: RESET_AFTER_FLASH = 1
flash-m4-run: flash-m4

reset:
	$(DFU) reset

download:
	$(DFU) read-all
backup: download
download-m7:
	$(DFU) read-m7
download-m4:
	$(DFU) read-m4

ifeq ($(TEST),m7)
verify: verify-m7
else
verify: check
	$(DFU) verify-both "$(M7_BIN)" "$(M4_BIN)"
endif
verify-m7: check-m7
	$(DFU) verify-m7 "$(M7_BIN)"
verify-m4: check-m4
	$(DFU) verify-m4 "$(M4_BIN)"

# ------------------------------------------------------------
# Analysis
# ------------------------------------------------------------
disasm: $(addprefix disasm-,$(DEFAULT_CORES))
disasm-m7: $(M7_ELF)
	"$(OBJDUMP)" -d -C "$<" > "$(BUILD)/m7.disasm"
disasm-m4: $(M4_ELF)
	"$(OBJDUMP)" -d -C "$<" > "$(BUILD)/m4.disasm"

info: $(addprefix info-,$(DEFAULT_CORES))
info-m7: $(M7_ELF)
	"$(SIZE)" "$<"
	"$(READELF)" -h -l -A "$<"
info-m4: $(M4_ELF)
	"$(SIZE)" "$<"
	"$(READELF)" -h -l -A "$<"

symbols: $(addprefix $(BUILD)/,$(addsuffix .elf,$(DEFAULT_CORES)))
	@for core in $(DEFAULT_CORES); do "$(NM)" -n -C "$(BUILD)/$$core.elf" > "$(BUILD)/$$core.symbols" || exit $$?; done

devices:
	lsusb -d 2341:
dfu:
	"$(DFU_UTIL)" -d 2341:0366 -l
enter-dfu:
	$(DFU) enter

setup:
	sudo apt install -y make binutils-arm-none-eabi gcc-arm-none-eabi dfu-util usbutils python3-pil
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
	rm -rf -- "$(BUILD_ROOT)"
help:
	@printf '%s\n' \
	 'make               Build M7 image application' \
	 'make image         Convert image on host (no ARM toolchain needed)' \
	 'make check-asset   Validate converted image on host' \
	 'IMAGE=image.png    Source; FORMAT=idx8 or rgb565; CROP=1 or 0' \
	 'make TEST=m7       Build M7 display test only' \
	 'make m7            Build M7 only' \
	 'make check         Check ELF addresses, vectors and binaries' \
	 'make flash         Write and verify selected test core(s); stay in DFU' \
	 'make flash-run     Flash, verify, then leave DFU on same device' \
	 'make reset         Leave existing DFU mode without flash writes' \
	 'make flash-m7      Write M7 only; verify, reset manually' \
	 'make download      Back up internal and external flash' \
	 'make download-m7 / download-m4   Read one partition' \
	 'make verify        Read back and compare selected firmware images' \
	 'make disasm        Generate per-core disassembly' \
	 'make info          Inspect ELF headers, segments and size' \
	 'make symbols       Generate symbol listings' \
	 'make devices / dfu / enter-dfu   USB and bootloader tools' \
	 'make setup / udev  One-time Linux configuration' \
	 'make clean         Remove build/ only'

# The converter checks the input on every requested build. Actual asset
# changes are tracked using a timestamp-preserving content digest.
.PHONY: FORCE image check-asset
FORCE:
$(IMAGE_BUILD)/stamp: FORCE scripts/generate-image.py
	"$(PYTHON)" scripts/generate-image.py "$$IMAGE" --output "$(IMAGE_BUILD)" --format "$$FORMAT" --crop "$$CROP" --max-width "$$MAX_WIDTH" --max-height "$$MAX_HEIGHT"

$(BUILD)/m7.o: $(IMAGE_BUILD)/stamp

image: $(IMAGE_BUILD)/stamp
check-asset: image
	"$(PYTHON)" scripts/check-asset.py "$(IMAGE_BUILD)"

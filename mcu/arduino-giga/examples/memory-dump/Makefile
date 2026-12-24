SHELL := /bin/bash
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

include config.mk
BUILD := $(CURDIR)/build
ELF := $(BUILD)/memory-dump.ino.elf
BIN := $(BUILD)/memory-dump.ino.bin
DFU := ../hello-world/scripts/dfu.sh
CHECK := ../hello-world/scripts/check-image.sh
PORT ?=
SERIAL ?=

.PHONY: all check backup flash-run clean test
all:
	"$(ARDUINO_CLI)" compile --fqbn "$(FQBN)" --build-path "$(BUILD)" "$(CURDIR)"
check: all
	bash "$(CHECK)" "$(CROSS)objdump" "$(CROSS)objcopy" m7 "$(ELF)" "$(BIN)"
backup:
	env PORT="$(PORT)" SERIAL="$(SERIAL)" BACKUPS="$(CURDIR)/backups" bash "$(DFU)" read-m7
flash-run: check
	env PORT="$(PORT)" SERIAL="$(SERIAL)" RESET_AFTER_FLASH=1 bash "$(DFU)" write-m7 "$(BIN)"
test:
	python3 -m unittest discover -s tests -v
clean:
	rm -rf -- "$(BUILD)"

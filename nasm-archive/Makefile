MAKEFLAGS += --no-print-directory

ifneq ($(filter clean,$(MAKECMDGOALS)),clean)
    ifeq ($(NASMENV),)
        $(warning [WARNING] NASMENV is not defined.)
        $(warning           $(CURDIR)/includes will be used)
    endif
endif

export ROOT_DIR   := $(CURDIR)
export BUILD_MODE ?= release
export BUILD_DIR  := $(ROOT_DIR)/build/$(BUILD_MODE)

export AS        := nasm
export LD        := /usr/bin/ld
export NASM_INC  := -I$(ROOT_DIR)/includes

ifeq ($(BUILD_MODE),debug)
    export ASFLAGS := -g -F dwarf
    export LDFLAGS := --as-needed
else
    export ASFLAGS :=
    export LDFLAGS := -s --as-needed
endif

export LIBS :=

SUBDIRS := $(sort $(dir $(wildcard */Makefile)))

.PHONY: all clean debug release $(SUBDIRS)

all: $(SUBDIRS)

release:
	@$(MAKE) BUILD_MODE=release all

debug:
	@$(MAKE) BUILD_MODE=debug all

$(SUBDIRS):
	@$(MAKE) -C $@

clean:
	rm -rf $(ROOT_DIR)/build

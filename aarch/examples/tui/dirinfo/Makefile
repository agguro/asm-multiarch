PROGRAM := dirinfo
VARIANT ?= subtree
EXTRA_INCLUDES := ../../../include/linux/file.inc
ifeq ($(VARIANT),subtree)
EXTRA_SOURCES := u64toa.s u64tohex.s
endif
vpath %.s ../../../lib/conversion
include ../input.mk

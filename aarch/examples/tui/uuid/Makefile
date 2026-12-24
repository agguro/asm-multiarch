PROGRAM := uuid
VARIANT ?= subtree
EXTRA_SOURCES := xorshift_step.s
ifeq ($(VARIANT),subtree)
EXTRA_SOURCES += print_stringz.s strlen.s
endif
vpath %.s ../../../lib/math ../../../lib/strings
include ../input.mk

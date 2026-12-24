PROGRAM := printenv
VARIANT ?= subtree
ifeq ($(VARIANT),archive)
EXTRA_SOURCES := write_string_bytes.s
else
EXTRA_SOURCES := print_stringz.s strlen.s
endif
vpath strlen.s ../../../lib/strings
include ../input.mk

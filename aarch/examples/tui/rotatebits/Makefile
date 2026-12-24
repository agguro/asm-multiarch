PROGRAM := rotatebits
VARIANT ?= subtree
ifeq ($(VARIANT),archive)
EXTRA_SOURCES := josephus.s nlz_bisect.s
else
EXTRA_SOURCES := print_stringz.s strlen.s u64tobin.s signed_rotate.s
endif
vpath %.s ../../../lib/math ../../../lib/conversion ../../../lib/strings
include ../input.mk

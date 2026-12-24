PROGRAM := exeapp2
HELPER := arguments
HELPER_SOURCE := ../../tui/arguments
HELPER_OBJECTS := main.o write_span.o
CONFIG ?= subtree
CONFIGS := archive subtree staging
ifeq ($(CONFIG),archive)
HELPER_CONFIG := archive
else
HELPER_CONFIG := subtree
HELPER_OBJECTS += print_stringz.o strlen.o u64toa.o
ifeq ($(CONFIG),staging)
OPTIONS := --defsym staging=1
else ifneq ($(CONFIG),subtree)
$(error select archive, subtree or staging)
endif
endif
include ../exec.mk

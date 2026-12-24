CONFIG ?= byte
CONFIGS := byte even odd
PROGRAM := $(if $(filter byte,$(CONFIG)),checkparitybit,checkparity)
ROUTINE := checkparity
OPTIONS := --defsym verify_bit=1
ifeq ($(CONFIG),odd)
OPTIONS += --defsym high_bit=1 --defsym odd=1
else ifeq ($(CONFIG),even)
OPTIONS += --defsym high_bit=1
else ifneq ($(CONFIG),byte)
$(error select byte, even or odd)
endif
include ../common.mk

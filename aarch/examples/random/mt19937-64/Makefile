PROGRAM := mt19937-64
CONFIG ?= array
VARIANT := $(CONFIG)
HEADERS := engine.inc array.inc
SELECTIONS := array fallback timed fixture
ARGS = CONFIG=$@
ifneq ($(filter timed fixture,$(CONFIG)),)
OPTIONS := --defsym wide=1 --defsym manual=1
ifeq ($(CONFIG),fixture)
OPTIONS += --defsym fixture=1
endif
else ifeq ($(CONFIG),fallback)
OPTIONS := --defsym fallback=1
else ifneq ($(CONFIG),array)
$(error select array, fallback, timed or fixture)
endif
include ../mt.mk

PROGRAM := mt19937-32
FORMAT ?= string
SEED ?= clock
VARIANT := $(FORMAT)-$(SEED)
ifeq ($(FORMAT),manual)
OPTIONS += --defsym manual=1
else ifneq ($(FORMAT),string)
$(error select string or manual)
endif
ifeq ($(SEED),fixture)
OPTIONS += --defsym fixture=1
else ifneq ($(SEED),clock)
$(error select clock or fixture)
endif
SELECTIONS := string-clock manual-clock string-fixture manual-fixture
ARGS = FORMAT=$(word 1,$(subst -, ,$@)) SEED=$(word 2,$(subst -, ,$@))
include ../mt.mk

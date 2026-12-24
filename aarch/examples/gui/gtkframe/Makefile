PROGRAM := gtkframe
FIRST ?= in
VARIANT ?= $(FIRST)
CONFIGS := in none
LOGO := yes
ifeq ($(VARIANT),in)
OPTIONS := --defsym FIRST_SHADOW=1
else ifeq ($(VARIANT),none)
OPTIONS := --defsym FIRST_SHADOW=0
else
$(error FIRST must be in or none)
endif
include ../../../common/gtk_window.mk

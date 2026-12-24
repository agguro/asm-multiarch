ROOT := ../..
MODULE := static
TEST_GROUP := libraries
EXPORTS := writestring
include $(ROOT)/common/pic_module.mk

all: $(DIR)/libstatic.a
$(DIR)/libstatic.a: $(LIB)
	ln -sfn $(notdir $<) $@

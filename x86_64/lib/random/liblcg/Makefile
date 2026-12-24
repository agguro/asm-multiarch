ROOT := ../../..
MODULE := liblcg
EXPORTS := init_entropy get_random_number
TEST_GROUP := random
CONFIG ?= imul
MODULE_ASFLAGS = -I $(ROOT)/include -al=$(@:.o=.lst)
ifeq ($(CONFIG),mul)
MODULE_ASFLAGS += --defsym full_product=1
else ifneq ($(CONFIG),imul)
$(error CONFIG must be mul or imul)
endif
include $(ROOT)/common/pic_module.mk
include ../registers.mk
$(OBJ): ../seed.inc $(ROOT)/include/linux/time.inc
.PHONY: variants
variants:
	+$(MAKE) CONFIG=imul test-all
	+$(MAKE) CONFIG=mul test-all

ROOT := ../../..
MODULE := libchaos
EXPORTS := init_entropy get_random_number
TEST_GROUP := random
MODULE_ASFLAGS = -al=$(@:.o=.lst)
include $(ROOT)/common/pic_module.mk
include ../registers.mk

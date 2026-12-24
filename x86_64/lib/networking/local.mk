ROOT := ../..
MODULE := local
EXPORTS := local_address local_connect send_request
TEST_GROUP := networking
include $(ROOT)/common/pic_module.mk
$(OBJ): local.mk

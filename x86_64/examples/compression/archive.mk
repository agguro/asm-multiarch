ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/ipc/wait_child.s $(ROOT)/lib/io/write_span.s
INCLUDES := ../launch.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../archive.mk
test smoke: check
	timeout 12 python3 -B -E ../test.py $(BIN)

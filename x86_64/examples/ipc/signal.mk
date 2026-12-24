ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/ipc/install_signal.s $(ROOT)/lib/io/write_span.s $(EXTRA)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../signal.mk
test smoke: check
	timeout 8 python3 -B -E test.py $(BIN)

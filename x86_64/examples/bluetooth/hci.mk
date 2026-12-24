ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(ROOT)/lib/bluetooth/address.s
INCLUDES := ../io.inc ../controller.inc
include $(ROOT)/common/pie.mk
$(OBJECTS): ../hci.mk
test smoke: check
	timeout 8 python3 -B -E ../fixture.py $(BIN)

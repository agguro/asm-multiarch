ROOT := ../../..
PROGRAM := sslsocket
SOURCES := main.s $(ROOT)/lib/networking/local.s $(ROOT)/lib/io/write_span.s
PROGRAM_LIBS := -l:libssl.so.3 -l:libcrypto.so.3
EXPECTED_NEEDED := libssl.so.3 libcrypto.so.3
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
test smoke: check
	timeout 20 python3 -B -E test.py $(BIN)

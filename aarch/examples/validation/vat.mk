HEADERS := ../vat_get.inc ../vat.mk
TESTER := ../vat_test.py
include ../../networking/client.mk
vpath read_exact.s $(ROOT)/lib/io
vpath %.s $(ROOT)/lib/cgi
$(BIN): $(OUT)/read_exact.o $(addprefix $(OUT)/,$(SUPPORT))

ROOT := ../../..
PROGRAM := sqlite-opendatabase
SOURCES := main.s
PROGRAM_LIBS := -l:libsqlite3.so.0 -l:libc.so.6
EXPECTED_NEEDED := libsqlite3.so.0 libc.so.6
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
.PHONY: callgrind memcheck
test smoke: check
	timeout 6 python3 -E test.py $(BIN)
callgrind memcheck: check
	timeout 16 python3 -E test.py $(BIN) $@

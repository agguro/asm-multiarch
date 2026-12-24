PROGRAM := mysqluuid
SUPPORT = $(ROOT)/lib/io/write_span.s
HEADERS := ../rows.inc ../session.inc
FIXTURE_SOURCE := ../session_fixture.s
FIXTURE_LIBS := -l:libc.so.6
TEST_SCRIPT := ../session_test.py
include ../mysql.mk
AS_OPTIONS += --defsym uuid_fixture=1

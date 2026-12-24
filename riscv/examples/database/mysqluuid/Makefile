PROGRAM := mysqluuid
SUPPORT := write_span.s
HEADERS := ../rows.inc ../session.inc
FIXTURE_SOURCE := ../session_fixture.s
FIXTURE_LIBS = -L$(SYSROOT)/lib -l:libc.so.6
TEST_SCRIPT := ../session_test.py
include ../mysql.mk
FLAGS += --defsym uuid_fixture=1

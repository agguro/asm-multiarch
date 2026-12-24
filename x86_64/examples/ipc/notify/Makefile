ROOT := ../../..
PROGRAM := notify
SOURCES := main.s
PROGRAM_LIBS := -l:libnotify.so.4 -l:libgobject-2.0.so.0 -l:libc.so.6
EXPECTED_NEEDED := libnotify.so.4 libgobject-2.0.so.0 libc.so.6
include $(ROOT)/common/pie.mk
test smoke: check
	timeout 12 /usr/bin/python3 -E test.py $(BIN)

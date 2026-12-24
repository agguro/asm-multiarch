ROOT := ../../..
PROGRAM := hello
SOURCES := main.s
include $(ROOT)/common/pie.mk

.PHONY: listing
listing: all
	$(AS) $(AS_OPTIONS) -al=$(DIR)/main.lst -o $(DIR)/listing.o main.s
test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py $(BIN) 'Hello world!'

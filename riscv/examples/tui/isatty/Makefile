PROGRAM := isatty
SOURCES := main.s write_span.s
ASSETS := ../../../include/linux.inc
vpath write_span.s ../../../lib/io
include ../../../common/gtk_window.mk
.PHONY: terminal
$(OUT)/terminal: $(OBJECTS) $(OUT)/unavailable.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -z defs -o $@ $^ -L$(SYSROOT)/lib -l:libc.so.6
terminal: $(OUT)/terminal
	$(CROSS)readelf -Whld $< >$(OUT)/terminal.headers
	grep -q 'Type:.*DYN' $(OUT)/terminal.headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/terminal.headers
	! grep -Eq 'TEXTREL|libgtk' $(OUT)/terminal.headers
	python3 -BE test.py $< $(QEMU) $(SYSROOT)
check: terminal
gui-test: real-terminal
.PHONY: real-terminal
real-terminal: link
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)

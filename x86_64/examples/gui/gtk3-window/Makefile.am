EXTRA_DIST = main.s mainwindow.s
CLEANFILES = main.o mainwindow.o window window-stripped
all-local: window
SUFFIXES = .s
.s.o:
	$(GAS) --64 --noexecstack --fatal-warnings -g -o $@ $<
window: main.o mainwindow.o
	$(BINUTILS_LD) -pie --dynamic-linker /lib64/ld-linux-x86-64.so.2 -z text -z noexecstack -z defs --as-needed -o $@ $^ $(GTK_LIBS) -lc
.PHONY: no-debug
no-debug: window
	$(STRIP) -s -o window-stripped window

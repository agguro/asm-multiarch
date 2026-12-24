SYSROOT = /usr/aarch64-linux-gnu
LOADER = /lib/ld-linux-aarch64.so.1
EXTRA_DIST = main.s mainwindow.s
CLEANFILES = main.o mainwindow.o window window-stripped
SUFFIXES = .s
.s.o:
	$(GAS) -march=armv8-a --fatal-warnings -g -o $@ $<
if ONLY_OBJECTS
all-local: main.o mainwindow.o
else
all-local: window
window: main.o mainwindow.o
	$(BINUTILS_LD) -pie --dynamic-linker $(LOADER) -z text -z noexecstack -z defs --as-needed -o $@ $^ -L$(SYSROOT)/lib $(GTK_LIBS) -l:libc.so.6
.PHONY: no-debug
no-debug: window
	$(STRIP) -s -o window-stripped window
endif

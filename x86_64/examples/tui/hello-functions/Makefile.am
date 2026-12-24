# Only custom GNU binutils recipes. No C language or runtime checks.
EXTRA_DIST = main.s print.s write_span.s
CLEANFILES = main.o print.o write_span.o hello hello-stripped
all-local: hello
SUFFIXES = .s
.s.o:
	$(GAS) --64 --noexecstack --fatal-warnings -g -o $@ $<
hello: main.o print.o write_span.o
	$(BINUTILS_LD) -pie --dynamic-linker /lib64/ld-linux-x86-64.so.2 -z text -z noexecstack -o $@ $^
.PHONY: no-debug
no-debug: hello
	$(STRIP) -s -o hello-stripped hello

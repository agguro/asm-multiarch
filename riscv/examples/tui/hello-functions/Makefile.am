# Only custom GNU binutils recipes. No C language or runtime checks.
LOADER = /lib/ld-linux-riscv64-lp64d.so.1
EXTRA_DIST = linux.inc main.s print.s write_span.s
CLEANFILES = main.o print.o write_span.o hello hello-stripped
all-local: hello
SUFFIXES = .s
.s.o:
	$(GAS) -march=rv64gc -mabi=lp64d -fPIC -mno-relax --noexecstack --fatal-warnings -g -o $@ $<
hello: main.o print.o write_span.o
	$(BINUTILS_LD) --no-relax -pie --dynamic-linker $(LOADER) -z text -z noexecstack -o $@ $^
.PHONY: no-debug
no-debug: hello
	$(STRIP) -s -o hello-stripped hello

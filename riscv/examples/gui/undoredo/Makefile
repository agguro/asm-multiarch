PROGRAM := undoredo
EXTRA_LIBS := libgdk_pixbuf-2.0.so.0
ASSETS := ../../../include/macros/gtk_menu.inc
include ../../../common/gtk_window.mk
.PHONY: callback
$(OUT)/probe: probe.s main.s $(ASSETS) Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -o $@.o $<
	$(CROSS)ld --no-relax -pie --gc-sections -e probe -z noexecstack -z text --dynamic-linker $(LOADER) -o $@ $@.o -L$(SYSROOT)/lib -l:libc.so.6
callback: $(OUT)/probe
	! $(CROSS)readelf -Wd $< | grep -q 'NEEDED.*libgtk'
	timeout 5 $(QEMU) -L $(SYSROOT) $<
check: callback

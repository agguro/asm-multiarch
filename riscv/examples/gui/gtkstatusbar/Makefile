PROGRAM := gtkstatusbar
LOGO := yes
include ../../../common/gtk_window.mk
.PHONY: callback
$(OUT)/probe: probe.s main.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -o $@.o $<
	$(CROSS)ld --no-relax -pie --gc-sections -e probe -z noexecstack -z text --dynamic-linker $(LOADER) -o $@ $@.o -L$(SYSROOT)/lib -l:libc.so.6
callback: $(OUT)/probe
	! $(CROSS)readelf -Wd $< | grep -q 'NEEDED.*libgtk'
	timeout 5 $(QEMU) -L $(SYSROOT) $< >$(OUT)/output
	printf 'Button OK clicked\nButton APPLY clicked\n' | cmp - $(OUT)/output
check: callback

PROGRAM := gtkiconview
LOGO := yes
ASSETS = $(addprefix $(PICTURES)/,debian.png mint.png fedora.png arch.png)
include ../../../common/gtk_window.mk
.PHONY: images
object: images
images: $(OUT)/main.o
	$(CROSS)objcopy --dump-section .rodata=$(OUT)/data.bin $< $(OUT)/copy.o
	python3 -BE -c 'from pathlib import Path; import sys; data=Path(sys.argv[1]).read_bytes(); assert all(data.count(Path(p).read_bytes()) == 1 for p in sys.argv[2:])' $(OUT)/data.bin $(PICTURES)/logo.png $(ASSETS)

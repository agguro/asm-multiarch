PROGRAM := exeapp3
include ../exec.mk
companion: $(OUT)/test.sh
$(OUT)/test.sh: test.sh Makefile
	install -Dm755 $< $@

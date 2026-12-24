PROGRAM := exeapp3
include ../exec.mk
companion: $(DIR)/test.sh
$(DIR)/test.sh: test.sh Makefile
	install -Dm755 $< $@

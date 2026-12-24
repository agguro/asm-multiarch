KIND := multithread
KERNEL = $(addprefix $(OUT)/,avx2_thread_bridge.o avx2_addarrays_float.o generate_data.o)
PROBE_SRC := guarded.s
TEST_SCRIPT := test.py
vpath generate_data.s ../../../lib/math/addarrays
vpath avx2_addarrays_float.s ../../../lib/math/addarrays
include ../arrays.mk
$(OUT)/uneven.o: main.s Makefile ../arrays.mk
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) --defsym uneven=1 -o $@ $<
$(OUT)/uneven: $(OUT)/uneven.o $(KERNEL)
	$(CROSS)ld $(LINK) -o $@ $^ -L$(SYSROOT)/lib -l:libc.so.6
test smoke: $(OUT)/uneven

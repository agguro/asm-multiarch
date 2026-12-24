# Signed minimum and maximum

This silent RV64GC Linux PIE follows nasm-archive/examples/math/minmax/minmax.asm
and the [Math/MinMax and staging versions](../../../../x86_64/examples/math/minmax/README.md).
Build with `make debug`. In a RISC-V 64 debugger break at result and
inspect a0 and a1 as signed integers. The ten original values give 12
and 89. The data slots minimum and maximum hold the signed halfwords.

The scan shifts the byte length right once and seeds both bounds with
the first complete halfword. LH sign extends each aligned value and ADDI advances the cursor.
Signed comparisons handle negative lists. Empty input yields two zeros.
The debugger slots make this scan non-reentrant.

`make test-all` passed release and DWARF under QEMU user. The main
program exited silently. A separate probe linked the same main.o and
checked six lists with and without a trailing odd byte, including both
signed extremes. Interactive debugger inspection was not performed.

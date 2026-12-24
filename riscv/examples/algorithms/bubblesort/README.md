# Three bubble sort pass bounds

Agguro's 2012 [Makefile](../../../../nasm-archive/projects/Bubblesort/Makefile)
selects three optimizingstep fragments. Their [lowercase counterparts](../../../../nasm-archive/projects/bubblesort/)
are identical, but the second main program forces step 2 and a descending
dataset. The review mains demonstrate steps 0 and 2 separately. Staging
showed step 2. This port follows the [maintained x86_64 version](../../../../x86_64/examples/algorithms/bubblesort/)
for all six combinations, including its fix for first-pass overreads.

Use GNU make and [the RV64GC LP64D tools](../../../README.md) from this directory.
Default settings are release, mixed and step 0. Outputs are isolated by
mode, data and step. Debug includes symbols. Host Callgrind would measure
the emulator, so the demo reports algorithm counters directly.

```sh
make -j3 optimize0 optimize1 optimize2
qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/mixed/step0/bubblesort
qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/mixed/step1/bubblesort
qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/mixed/step2/bubblesort
make DATA=descending OPTIMIZE_STEP=2 BUILD_MODE=debug test
make check smoke size disasm
make -j4 test-all
make clean
```

[sort.s](sort.s) exports bubble_sort. RISC-V psABI a0 points to writable
signed 64-bit elements and a1 gives their count. A null empty array is
valid. Comparisons and swaps return in a0 and a1. The leaf uses a0–a7,
t0–t4. Each overlapping load advances one element. Only strictly
inverted pairs undergo the original three XOR operations.

| Step | Next pass after a swap | Mixed comparisons | Descending comparisons |
|---|---|---:|---:|
| 0 | Full range | 841 | 72 |
| 1 | Skip one more maximum | 435 | 36 |
| 2 | Stop before the last swapped right index | 409 | 36 |

The program prints both arrays in signed decimal fields and both counts.
Mixed and descending inputs take 246 and 36 swaps respectively. Python 3
checks every output byte and sends [nine vectors](../../../../x86_64/tests/vectors/bubblesort.json)
to a separate target caller at two alignments. QEMU user tests passed
for steps 0, 1, 2, 0 in both modes on both datasets, including canaries,
s0–s11 and stack checks. Unaligned pairs use byte loads and stores.

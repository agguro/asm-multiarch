# Signed bubble sort: three pass bounds

From this directory on Linux x86-64, use GNU make and binutils (loader
`/lib64/ld-linux-x86-64.so.2`, override LOADER if needed). No libc or CRT.
Each target builds a PIE with the same basename in its own directory.

```sh
make -j3 optimize0 optimize1 optimize2
build/release/mixed/step0/bubblesort
build/release/mixed/step1/bubblesort
build/release/mixed/step2/bubblesort
make DATA=descending OPTIMIZE_STEP=2 debug
build/debug/descending/step2/bubblesort
make check smoke disasm size
make test-all
make clean
```

Default: release, mixed, step 0. Use BUILD_MODE=debug or release, DATA=mixed
or descending and OPTIMIZE_STEP=0, 1 or 2 for individual check/test targets.
Optional `make profile` runs the debug selection under bounded Callgrind
instead of running profiling as a side effect of compilation.

## Mechanics and expected results

The demo prints both arrays, signed fields right-aligned in 20 columns, then
the comparisons (iterations) and swaps. Each LODSQ pair overlaps the next
pair by one element. Compare signed values and XOR-swap only strict inversions.

| Step | Next pass | Mixed comparisons | Descending comparisons |
|---|---|---:|---:|
| 0 | Scan full length until no swaps | 841 | 72 |
| 1 | Drop one maximum each pass, also stop on no swaps | 435 | 36 |
| 2 | Exclude the suffix beginning at the last swap | 409 | 36 |

Swaps are 246 and 36 respectively. The teaching routine in sort.s can also
be assembled separately with `as --64 --defsym STEP=1 -o build/sort.o sort.s`
after creating build/. SysV AMD64: bubble_sort takes a writable signed
64-bit array in RDI and count in RSI, returns comparisons in RAX and swaps
in RDX; see source for clobbers. No special CPU extensions.

## Provenance and verification

Agguro's 2012 demonstration cites https://en.wikipedia.org/wiki/Bubble_sort.
The two nasm-archive/projects directories Bubblesort and bubblesort have
identical optimizingstep0/1/2 fragments. The uppercase Makefile selects
three methods and defaults to 0 with 30 mixed elements. The lowercase
source forces 2 with nine descending values, has a malformed step-0
conditional, and the x86_64/examples/tui/basics/bubblesort recipe references
missing fragments. The corresponding nasm-review ports and staging
algorithms/bubblesort do not expose all choices. See ../../../sources.tsv.

Steps 1 and 2 formerly compared index n on pass one, potentially sorting
adjacent data. All bounds now start at n-1. Counters intentionally reflect
only valid comparisons. Decimal formatting uses unsigned magnitude for
INT64_MIN and never leaks a set direction flag.

Native test-all passed both modes, both arrays and 0→1→2→0 switching.
Python 3 verifies complete stdout, swaps against inversion counts, bounds,
canaries, nonvolatile registers and DF on nine vectors at two alignments.
All three uppercase originals assembled and linked in temporary storage;
mixed step 0 matched stdout byte for byte. The unsafe originals for 1 and
2 were not run. GDB verified count 30 at entry for mixed debug step 2.

# Historical 32-bit Mersenne Twister

Agguro, 2013. The two NASM copies in projects/mersenne-twister and
examples/pseudo-random-generators cite Matsumoto and Nishimura.
The [x86 implementation](../../../../x86_64/examples/random/mt19937-32/README.md)
and [RV64 port](main.s) retain the historical double twist at startup
and the 31-bit masks on updated state and output. These choices
change the sequence relative to standard MT19937.

Initialize takes the seed in a0, expands 624 dwords using 1812433253
and invokes GenerateNumbers. The twist uses displacement 397 and
updates the state in place. ExtractNumber twists at index zero and
returns a tempered result in a0. The private state supports one stream.

Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/string-clock/mt19937-32`.
Expect about 13 MB. The [report](../mt_report.inc) seeds with the low
32 bits of realtime seconds times nanoseconds. It times generation
and storage of a million numbers before printing ten fields per row.
Clock and output errors exit one.

FORMAT=string uses stores below the pointer before each decrement. FORMAT=manual uses
explicit decrements and a separate zero case. SEED=fixture selects
5489. Both formatters return the span in a1 and length in a2.
`make -j4 test-all` or `make variants` verified every field of all
eight builds under QEMU including exact fixed sequences, live ranges,
timing layout and failed output. The original [numbers.txt](../../../../nasm-archive/projects/mersenne-twister/MT19937-32/numbers.txt)
has no recorded seed. Pass its path to test.py for a structural check.

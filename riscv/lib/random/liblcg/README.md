# High-word congruential generator

Roberto Aguas Guerreiro [agguro]. [liblcg.s](liblcg.s) retains the
two tui/pseudo_random implementations through the [x86 API](../../../../x86_64/lib/random/liblcg/README.md).
The [seed helper](../seed.inc) takes a nonzero a0 seed or selects
CLOCK_REALTIME seconds XOR nanoseconds for zero. init_entropy returns
the stored seed in a0, zero on clock failure.

get_random_number takes no arguments and returns the high dword in
a0 after updating the full state to (69069 × state + 362437) modulo
2^64. Serialize access to this educational stream. The historical
CONFIG=imul selection uses MUL and ADD for the low product and increment.
CONFIG=mul retains the full unsigned product with MULHU and MUL,
then discards the upper half before the addition.

Run `make` for PIC liblcg.a, liblcg.so and listings. Default
`make -j4 test-all` or `make variants` covers both multiplications
in release and DWARF under QEMU. Archive and shared probes each
checked preserved integer registers and 6,144 draws across six seeds
including the value returned by automatic initialization.

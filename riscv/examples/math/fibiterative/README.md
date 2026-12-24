# Iterative Fibonacci

Agguro, 2013. See [the x86_64 history](../../../../x86_64/examples/math/fibiterative/README.md).
Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/fibiterative/fibiterative`.
PROGRAM=fibonacci selects the sibling heading. The loop exchanges
the register pairs for the current and previous terms, initially F(0)
and F(−1). SLTU captures the carry from the low half. The first carry out
of the high half ends the sequence before printing a wrapped value.

Timing includes output. Tests compare all 187 terms up to F(186) with
Python integers, including the final 39-digit number. `make borrow`
feeds deterministic times into the duration macro and checks a borrow
across a second, padding, zero and backwards time.

Use `make variants` to check both names in release and DWARF under QEMU
user. GNU as and ld produce RV64GC PIEs and listings in build/<mode>/<name>.
The [variable-width formatter](../../../lib/math/README.md) divides four
32-bit limbs and skips zero high limbs. Elapsed CLOCK_REALTIME has nine
fractional digits. Backwards time and returned clock or write errors exit 1.
Native Callgrind remains unrun.

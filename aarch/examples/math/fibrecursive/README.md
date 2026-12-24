# Recursive Fibonacci

Agguro, 2013. See [the x86_64 history](../../../../x86_64/examples/math/fibrecursive/README.md).
Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/fibrecursive/fibrecursive 12`.
The result is fib(12)=144. PROGRAM=fibrec selects the other usage text.
One or two ASCII digits select 0 through 50. Invalid input prints help
and returns zero. Each non-base call saves n−1 and F(n−1) in separate
slots in a 32-byte frame, then adds F(n−2). Runtime grows exponentially.

Only the calculation and call overhead are timed. Tests compare 0 through
30 with iterative results, including leading zeros and invalid input.
`make boundary` assembles an instrumented copy that checks 50 at the first
function entry. It does not evaluate F(50).

Use `make variants` to check both names in release and DWARF under QEMU
user. GNU as and ld produce Armv8-A PIEs and listings in build/<mode>/<name>.
The [variable-width formatter](../../../lib/math/README.md) divides four
32-bit limbs and skips zero high limbs. Elapsed CLOCK_REALTIME has nine
fractional digits. Backwards time and returned clock or write errors exit 1.
Native Callgrind remains unrun.

# Recursive Fibonacci

Agguro (2013). Run `make` and `build/release/fibrecursive/fibrecursive 12`
to see `fib(12)=144` followed by wall time in seconds. One or two ASCII
digits select 0 through 50. Large arguments can take minutes. Every
non-base case calls Fibonacci twice, so the stack grows linearly while
the call count grows exponentially.

The archive, review, staging and Math/Fibonacci/Recursive versions
keep n−1 and F(n−1) in two stack slots. F(n−2) returns directly in RAX
for the addition. The private routine takes and returns RAX, preserves
RBP and aligns both calls. Values below two return unchanged. The
fibonaccirecursively sibling has distinct usage text and executable name
selected by `make PROGRAM=fibrec`.

Linux AMD64 PIE, GNU as and ld, no CRT. The [driver](../recursive.inc)
checks input, times just the calculation with CLOCK_REALTIME and emits
nine fractional digits. The [decimal helper](../decimal.s) retains the
original four-limb conversion with enough space for every limb. Usage
goes to stdout with status 0 including for empty input. Clock and output
errors return 1.

`make variants` checks both names in release and DWARF builds with listings,
ELF inspection and Python tests of 0..30, malformed arguments, leading
zeros and /dev/full. `make boundary` uses GDB to check 50 at function
entry without running the exponential calculation. `make callgrind`
profiles 12. Use `make clean` to remove build products.

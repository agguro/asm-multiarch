# Two 64-bit Mersenne Twister demonstrations

GNU as and ld build Linux AArch64 PIEs with listings and no CRT.
Select the configuration with `make CONFIG=array` and run under qemu-aarch64 with -L /usr/aarch64-linux-gnu
`build/release/array/mt19937-64`, substituting the name below as needed.
Use `make debug` for DWARF. Failed output and clock errors exit 1.

| CONFIG | Initialization and output |
| --- | --- |
| array (default) | Four key words, 1000 outputs in 200 rows of five with trailing spaces |
| fallback | Archive's uninitialized-index path, seed 5489, same layout |
| timed | Subtree adaptation, CLOCK_REALTIME seed, one million outputs in ten-column rows |
| fixture | Timed adaptation with fixed seed 5489 for repeatable tests |

The [archive implementation](array.inc) cites Takuji Nishimura and Makoto
Matsumoto's [2004/9/29 C version](http://www.math.hiroshima-u.ac.jp/~m-mat/MT/emt.html).
After scalar expansion from 19650218, it mixes the keys in two passes,
sets the top bit of word zero and leaves the first twist due. The
[engine](engine.inc) uses the archive's two loops and separate last
word. Like the GNU-as review it loads the full 64-bit matrix constant
into a register. Writing a 32-bit register already clears its upper half.

The two identical MT19937-64 subtree sources instead use a single loop
with explicit index wrap. They seed with seconds times nanoseconds,
perform an early twist and twist again on first extraction. The
[report](../mt_report.inc) times only generation and storage, then
prints about 21 MB with 20-character fields and a normalized fraction
of a second. The output array and index stay separate from the generator's
scratch registers. Both versions use 312 state words, offset 156 and
the same tempering shifts. The routines operate on single-instance
private state. ExtractNumber returns an unsigned quadword in x0.

`make variants` checks style, ELF metadata and all four configurations
in stripped and DWARF builds. Python compares all fixed-seed outputs
against a separate recurrence, checks every clock-seeded field for
range and alignment and exercises /dev/full. `make clean` removes builds.

Both QEMU builds passed every [x86 reference case](../../../../x86_64/examples/random/mt19937-64/README.md).
The timed driver uses AArch64 pre-indexed stack operations and the
manual decimal conversion variant. The archive path uses its separate
20-byte padded formatter.

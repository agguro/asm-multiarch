# CPUID vendor ID

On Linux AMD64 use `make` and `build/release/subtree/cpuid`, or
`make VARIANT=archive debug` and `build/debug/archive/cpuid`.
Both GNU as / ld PIE builds depend on lib/io/write_span.

The NASM and review approach uses shift/mask and patches one writable
message. The subtree and staging approach tests a mask directly and
writes three spans, keeping the fixed text read-only. Use native 64-bit
flags transfers throughout: restore ID before comparing so the branch
does not depend on the original ZF. Leaf zero gives EBX, EDX, ECX in
that order. The educational ID probe does not detect OS restrictions
on CPUID execution. The unsupported path is not native-testable here.

`make variants` passed release and DWARF tests for both variants.
Python 3 compares exact output with Linux vendor_id and checks exit 1
on /dev/full. The archive debug build also ran under GDB.

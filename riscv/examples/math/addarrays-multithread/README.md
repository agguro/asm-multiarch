# POSIX threads and RVV addition

The [x86_64 driver](../../../../x86_64/examples/math/addarrays-multithread/README.md)
maps three private arrays and times thread creation through the final
join. This RV64GC port checks Linux HWCAP F, D and V (exit 77 if
absent), broadcasts 1.5 and 2.5 and adds a million binary32 pairs.
RVV register pairs cover the original eight lanes. Scalar tails handle
partial blocks. Historical function names identify the original examples.

Half the online CPUs, rounded down and clamped to 1–128, determine the
worker count. Each worker receives a private 32-byte descriptor with
three pointers and an element count. The final slice gets the remainder.
The LP64D pthread bridge returns NULL. Joins precede the full result
check. The monotonic clock measures emulated execution including thread
overhead. Process exit releases mappings and stops all threads on error.
Mapping, clock, CPU discovery, thread, verification and output errors exit 1.

Use GNU cross-binutils and target glibc with pthread symbols. Run
`make` and `qemu-riscv64 -cpu rv64,v=true,vlen=128,vext_spec=v1.0 -L /usr/riscv64-linux-gnu build/release/addarrays-multithread`.
`make test-all` checks release and debug, actual CPU discovery and a
six-CPU fixture with three workers, timing format, failed flush and
102 guarded broadcast/bridge calls covering counts 0–33 and both aliases.

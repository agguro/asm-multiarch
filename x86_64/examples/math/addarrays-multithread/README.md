# POSIX threads and AVX2 addition

On Linux AMD64 with AVX2 and pthread symbols in libc, run `make` and
`build/release/addarrays-multithread`. The program maps three private arrays
of one million floats, broadcasts 1.5 and 2.5 into the inputs and times
thread creation through the last join using the monotonic clock.

As in tui/math/addarrays/multithread and its staging copy, worker count
is half the online CPUs rounded down, with a minimum of one. A cap of
128 protects the ID and argument tables. The last worker gets any remainder.
The bridge reads destination, two sources and count from four consecutive
64-bit fields. The [worker](../../../lib/math/addarrays/avx2_addarrays_float.s)
adds eight floats with AVX then finishes individual elements. The register
broadcast in [generate_data](../../../lib/math/addarrays/generate_data.s)
requires AVX2. Both accept zero counts and unaligned vectors.

The driver checks every result before printing the endpoint sample.
Mapping, clock, thread, verification and output failures exit with status 1.
Process exit releases the private mappings. `make test-all` checks both
builds, the timing format and partition arithmetic, failed output, and
guarded calls for counts 0 through 33. `make check` only inspects the build.

# Two passes through the counter

Karsten Scheibler’s [i386 example](../../../../x86_64/non-pie/legacy/smc_example3/README.md)
starts at five and adds eight. On the second visit six NOP words
replace the initializer and five additions. The caller supplies zero
and selects a different continuation in x19. The two lines retain the
original ebx label for comparison.

See [build and permission checks](../README.md). Both QEMU modes
matched [0D then 03](expected.txt) and exited silently with status
one on the forced initial failure.

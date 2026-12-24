# Explicit continuation

The [x86 example](../../../../x86_64/examples/system/smc_example4/README.md)
credits [CasseroleBoi](https://stackoverflow.com/questions/4812869/how-to-write-self-modifying-code-in-x86-assembly).
Here x19 holds the continuation formerly in R15. The copied four
instructions use a message address prepared in x1 before transfer.
Neither branch sets the link register.

See [build and permission checks](../README.md). Both QEMU modes
printed the [status and greeting](expected.txt) on success and only
[the diagnostic](failed.txt) on the forced error.

# Jump back through R15

The subtree credits [CasseroleBoi](https://stackoverflow.com/questions/4812869/how-to-write-self-modifying-code-in-x86-assembly).
This example copies a fixed block and jumps to it with a continuation
address in R15. The copied block writes a greeting and jumps back.
Loading the message pointer before transfer avoids the staging version's
displaced RIP-relative reference. A failed protection change stops the
program before the jump.

Run `make test-all` to check release and DWARF static PIE builds with
strace, both successful output lines, and the denied mprotect path.
The private page changes from writable to executable after copying.

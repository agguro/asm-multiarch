# Two greetings

Karsten Scheibler (2004-AUG-09), AMD64 rewrite by agguro (2023-OCT-21).
The [PIE example](../../../../x86_64/examples/system/smc_example1/README.md)
and [i386 version](../../../../x86_64/non-pie/legacy/smc_example1/README.md)
share one fixed write sequence here. After the first greeting the copy
gets a RET and new address and length instructions. The default uses
AUIPC and ADDI to reference inline text. `make LAYOUT=literal` stores a full LP64
pointer after RET and loads it with AUIPC and LD, retaining the absolute-pointer
lesson without fixing the process address.

See [build and permission checks](../README.md). Both layouts passed
both QEMU modes and failure builds. Expect `Hello World!` followed by
`This code was modified!` or, on failure, `syscall mprotect error`.

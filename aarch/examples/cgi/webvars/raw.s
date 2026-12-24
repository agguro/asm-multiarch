// =============================================================================
// Project:      asm-linux-maintenance
// File:         raw.s
// Description:  Test-only entry for envp records normalized by QEMU user.
// Architecture: AArch64 | Armv8-A Linux LP64 process entry
// =============================================================================

    .section .text
    .p2align 2

// Harness passes three argv entries, a separator and synthetic raw strings.
// Reduce argc to three. The old argv terminator now ends the new envp.
// Transfer the aligned initial stack to the unchanged program entry.
    .global raw_start
    .type   raw_start, %function
raw_start:
    ldr     x0, [sp]
    cmp     x0, #4
    b.lo    .Lmissing
    mov     x0, #3
    str     x0, [sp]
    str     xzr, [sp, #32]          // argv[3] becomes the null separator
    b       _start
.Lmissing:
    mov     x0, #2
    mov     x8, #93                 // Linux exit
    svc     #0
    .size   raw_start, .-raw_start

    .section .note.GNU-stack,"",%progbits

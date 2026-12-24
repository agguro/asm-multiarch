// =============================================================================
// Project:      asm-linux-maintenance
// File:         page.inc
// Description:  Isolate one fixed classroom example from its editing code.
// Architecture: AArch64 | Armv8-A Linux process entry
// =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536           // Multiple of every arm64 Linux page size
    .equ    READ_WRITE, 3
    .equ    READ_EXEC, 5

    .section .bss
    .balign REGION
page:
    .skip   REGION

    .section .text
    .p2align 2

// Each single-threaded example uses only the first 64 bytes. Clean
// every word to the point of unification without assuming a line size.
// Invalidate instructions after the data barrier and synchronize before
// fetching. Clobber x0-x3, x8 and flags. Stop on any permission failure.
    .macro  protect mode
    adr     x0, page
    .if     \mode == READ_EXEC
    .irp    operation, dc, ic
    mov     x3, x0
    mov     x2, #16
.Lsync\@\operation:
    .ifc    \operation,dc
    dc      cvau, x3
    .else
    ic      ivau, x3
    .endif
    add     x3, x3, #4
    subs    x2, x2, #1
    b.ne    .Lsync\@\operation
    dsb     ish
    .endr
    isb
    .endif
    .ifdef  DENY
    add     x0, x0, #1              // Test EINVAL with an unaligned base.
    .endif
    mov     x1, #REGION
    mov     x2, #\mode
    mov     x8, #SYS_MPROTECT
    svc     #0
    cbnz    x0, .Lfailure
    .endm

// Exit from the original text only. Optional fixed diagnostic on stdout.
    .macro  finish
    mov     x0, #0
    b       .Lexit
.Lfailure:
    .ifdef  FAILURE_LEN
    mov     x0, #STDOUT
    adr     x1, failure
    mov     x2, #FAILURE_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    .endif
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .endm

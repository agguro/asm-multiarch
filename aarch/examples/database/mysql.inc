// =============================================================================
// Project:      asm-linux-maintenance
// File:         mysql.inc
// Description:  Bind the required MySQL functions directly or through dlsym.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .ifndef DIRECT
    .section .rodata
.Lnames:
    .asciz  "libmysqlclient.so"
    .asciz  "libmysqlclient.so.24"
    .asciz  "libmysqlclient.so.21"
    .asciz  "libmariadb.so.3"
    .byte   0
.Lmissing:
    .ascii  "MySQL client library or required function unavailable.\n"
    .equ    MISSING_LEN, .-.Lmissing
    .equ    RTLD_NOW, 2

    .section .bss
    .balign 8
.Lclient:
    .skip   8

    .section .text
    .p2align 2

// Private startup call without arguments. Keep the first library handle
// for process life. Exit 1 on missing library or symbol. Volatile registers
// and NZCV may change. The caller must initialize once before resolving.
    .type   open_client, %function
open_client:
    stp     x19, x30, [sp, #-16]!
    adr     x19, .Lnames
.Ltry:
    mov     x0, x19
    mov     w1, #RTLD_NOW
    bl      dlopen
    cbnz    x0, .Lfound
.Lskip:
    ldrb    w1, [x19], #1
    cbnz    w1, .Lskip
    ldrb    w1, [x19]
    cbnz    w1, .Ltry
.Lunavailable:
    mov     x0, #2                  // Standard error
    adr     x1, .Lmissing
    mov     x2, #MISSING_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    mov     x0, #1
    mov     x8, #SYS_EXIT
    svc     #0
.Lfound:
    adr     x1, .Lclient
    str     x0, [x1]
    ldp     x19, x30, [sp], #16
    ret
    .size   open_client, .-open_client
    .endif

    .macro  initialize_client
    .ifndef DIRECT
    bl      open_client
    .endif
    .endm

    .macro  resolve symbol
    .ifndef DIRECT
    .pushsection .rodata
.Lname_\symbol:
    .asciz  "\symbol"
    .popsection
    .pushsection .bss
    .balign 8
.Lptr_\symbol:
    .skip   8
    .popsection
    adr     x0, .Lclient
    ldr     x0, [x0]
    adr     x1, .Lname_\symbol
    bl      dlsym
    cbz     x0, .Lunavailable
    adr     x1, .Lptr_\symbol
    str     x0, [x1]
    .endif
    .endm

    .macro  client_call symbol
    .ifdef  DIRECT
    bl      \symbol
    .else
    adr     x16, .Lptr_\symbol
    ldr     x16, [x16]
    blr     x16
    .endif
    .endm

# =============================================================================
# Project:      asm-linux-maintenance
# File:         mysql.inc
# Description:  Bind the required MySQL functions directly or through dlsym.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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

# Private startup call without arguments. Keep the first library handle
# for process life. Exit 1 on missing library or symbol. Volatile registers
# may change. The caller must initialize once before resolving.
    .type   open_client, @function
open_client:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    lla     s1, .Lnames
.Ltry:
    mv      a0, s1
    li      a1, RTLD_NOW
    call    dlopen
    bnez    a0, .Lfound
.Lskip:
    lbu     a1, 0(s1)
    addi    s1, s1, 1
    bnez    a1, .Lskip
    lbu     a1, 0(s1)
    bnez    a1, .Ltry
.Lunavailable:
    li      a0, 2                   # Standard error
    lla     a1, .Lmissing
    li      a2, MISSING_LEN
    li      a7, SYS_WRITE
    ecall
    li      a0, 1
    li      a7, SYS_EXIT
    ecall
.Lfound:
    lla     a1, .Lclient
    sd      a0, 0(a1)
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   open_client, .-open_client
    .endif

    .macro  initialize_client
    .ifndef DIRECT
    call    open_client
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
    lla     a0, .Lclient
    ld      a0, 0(a0)
    lla     a1, .Lname_\symbol
    call    dlsym
    beqz    a0, .Lunavailable
    lla     a1, .Lptr_\symbol
    sd      a0, 0(a1)
    .endif
    .endm

    .macro  client_call symbol
    .ifdef  DIRECT
    call    \symbol
    .else
    lla     t0, .Lptr_\symbol
    ld      t0, 0(t0)
    jalr    t0
    .endif
    .endm

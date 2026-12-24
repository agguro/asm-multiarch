# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Return key samples or exercise mappings and interrupted delays.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_SETITIMER, 103
    .equ    SIGALRM, 14
    .equ    PROJECTS, 258
    .equ    PAGES, 128

    .section .rodata
    .balign 8
timer:
    .quad   0, 0, 0, 50000          # One shot after 50 ms
    .section .bss
    .balign 8
results:
    .skip   PROJECTS * 8

    .section .text
    .p2align 2
# With one path argument report keys for projects 0 through 257.
# Without arguments output page sizes followed by four sleep results.
    .global _start
    .type   _start, @function
_start:
    lla     s1, results
    li      s2, 0
    ld      t0, 0(sp)
    li      t6, 1
    beq     t0, t6, .Lpages
    ld      s3, 16(sp)
.Lkey:
    mv      a0, s3
    mv      a1, s2
    call    ftok
    slli    t0, s2, 3
    add     t0, t0, s1
    sd      a0, 0(t0)
    addi    s2, s2, 1
    li      t6, PROJECTS
    bltu    s2, t6, .Lkey
    j       .Lwrite
.Lpages:
    call    pagesize
    slli    t0, s2, 3
    add     t0, t0, s1
    sd      a0, 0(t0)
    addi    s2, s2, 1
    li      t6, PAGES
    bltu    s2, t6, .Lpages
    li      a0, -1
    call    sleep
    sd      a0, PAGES*8(s1)
    li      a0, 0
    call    sleep
    sd      a0, (PAGES+1)*8(s1)
    li      a0, 1
    call    sleep
    sd      a0, (PAGES+2)*8(s1)
    li      a0, SIGALRM
    lla     a1, handler
    li      a2, 0
    call    install_signal
    bnez    a0, .Lbad
    li      a0, 0                   # ITIMER_REAL for this process only
    lla     a1, timer
    li      a2, 0
    li      a7, SYS_SETITIMER
    ecall
    bnez    a0, .Lbad
    li      a0, 2
    call    sleep
    sd      a0, (PAGES+3)*8(s1)
    addi    s2, s2, 4
.Lwrite:
    li      a0, STDOUT
    mv      a1, s1
    slli    a2, s2, 3
    call    write_span
    slli    t0, s2, 3
    sub     a0, a0, t0
    snez    a0, a0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Consume SIGALRM and return through the kernel signal trampoline.
    .type   handler, @function
handler:
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits

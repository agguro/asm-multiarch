# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Animate three independent counters with fork and wait4.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    SYS_GETPID, 172
    .equ    SYS_NANOSLEEP, 101

    .section .rodata
clear:
    .ascii  "\033[H\033[2J\033[?25l"
clear_end:
waiting:
    .ascii  "\033[H\033[30C(waiting for children to finish)\033[H"
waiting_end:
finished:
    .ascii  "\033[H\033[30CAll children are done, program terminated.\033[H\033[3B\033[?25h"
finished_end:
error:
    .ascii  "\033[?25hAn error occurred\n"
error_end:


    .section .data
    .equ    iterations, 0
    .equ    delay, 8
    .equ    fast_delay, 24
    .equ    text, 40
    .macro  process name, row, ticks, seconds, nanos, fast
    .quad   \ticks, \seconds, \nanos, 0, \fast
    .if     \row
    .ascii  "\033[H\033[\row\()B"
    .else
    .ascii  "\033[H\033[1G"
    .endif
    .ascii  "\name: [PID: "
    .fill   20, 1, 32
    .ascii  "] 0   \033[H"
    .endm

    .balign 8
Parent:
    process Parent, 0, 15, 1, 0, 2000000
Parent_end:
    .equ    digit, text+7+6+8+20+2  # Cursor, label, PID prefix, PID, closing bracket and space
    .balign 8
Child1:
    process Child1, 1, 21, 0, 500000000, 1000000
    .balign 8
Child2:
    process Child2, 2, 15, 2, 0, 4000000

    .section .bss
    .balign 8
remaining:
    .skip   16

    .section .text
    .p2align 2
    .macro  message label
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    li      a0, STDOUT
    call    write_span
    .endm

    .macro  spawn record
    lla     s1, \record
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfailed
    beqz    a0, .Lchild
    addi    s3, s3, 1
    .endm

# Linux entry. Only the parent creates children. Keep track of successful
# clones in s3 so even a failed second clone leaves no child to reap.
    .global _start
    .type   _start, @function
_start:
    li      s2, delay
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lbegin
    ld      a1, 16(sp)
    lbu     a0, 0(a1)
    li      t6, '-'
    bne     a0, t6, .Lbegin
    lbu     a0, 1(a1)
    li      t6, 'f'
    bne     a0, t6, .Lbegin
    lbu     a0, 2(a1)
    bnez    a0, .Lbegin
    li      s2, fast_delay
.Lbegin:
    mv      s3, zero
    mv      s4, zero
    message clear
    bltz    a0, .Lerror
    spawn   Child1
    spawn   Child2
    lla     s1, Parent
    call    counter
    bnez    a0, .Lfailed
    message waiting
    bgez    a0, .Lwait
.Lfailed:
    li      s4, 1
.Lwait:
    beqz    s3, .Lcheck
    li      a0, -1
    call    wait_child
    bltz    a0, .Lerror
    or      s4, s4, a1
    addi    s3, s3, -1
    j       .Lwait
.Lcheck:
    bnez    s4, .Lerror
    message finished
    bltz    a0, .Lerror
    mv      a0, zero
    j       .Lexit
.Lchild:
    call    counter
    j       .Lexit
.Lerror:
    message error
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private counter reads record s1 and interval offset s2. Update its
# PID and digit in private memory. Return 0 or 1, clobber volatile registers.
    .type   counter, @function
counter:
    addi    sp, sp, -16
    sd      s5, 0(sp)
    sd      ra, 8(sp)
    li      a7, SYS_GETPID
    ecall
    addi    a1, s1, digit-2
    li      a2, 10
.Ldecimal:
    divu    a3, a0, a2
    remu    a4, a0, a2
    addi    a4, a4, '0'
    addi    a1, a1, -1
    sb      a4, 0(a1)             # Fill the PID field from the right
    mv      a0, a3
    bnez    a0, .Ldecimal
    ld      s5, iterations(s1)
.Ltick:
    addi    a1, s1, text
    lla     a2, Parent_end
    lla     t0, Parent+text
    sub     a2, a2, t0
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    beqz    s5, .Lok
    add     a0, s1, s2
.Lsleep:
    lla     a1, remaining
    li      a7, SYS_NANOSLEEP
    ecall
    li      t6, -EINTR
    bne     a0, t6, .Lawake
    mv      a0, a1
    j       .Lsleep
.Lawake:
    bltz    a0, .Lbad
    lbu     a0, digit(s1)
    xori    a0, a0, 1
    sb      a0, digit(s1)
    addi    s5, s5, -1
    bne     s5, zero, .Ltick
    li      a0, 100                 # Store "done" at the unaligned digit field
    sb      a0, digit(s1)
    li      a0, 111
    sb      a0, digit+1(s1)
    li      a0, 110
    sb      a0, digit+2(s1)
    li      a0, 101
    sb      a0, digit+3(s1)
    j       .Ltick
.Lbad:
    li      a0, 1
    j       .Lreturn
.Lok:
    mv      a0, zero
.Lreturn:
    ld      s5, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   counter, .-counter

    .section .note.GNU-stack,"",@progbits

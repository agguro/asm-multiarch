# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Share an atomic line budget among three raw Linux threads.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Source http://nullprogram.com/blog/2015/05/15/

    .include "linux.inc"
    .equ    SYS_MMAP, 222
    .equ    SYS_CLONE, 220
    .equ    SYS_EXIT_GROUP, 94
    .equ    stack_size, 4096*1024
    .equ    map_flags, 0x122        # Private, anonymous, grows down
    .equ    prot_rw, 3
    .equ    share, 0xf00            # VM, FS, FILES, SIGHAND
    .equ    clone_flags, share|0x80018000# IO, THREAD, PARENT

    .section .data
    .balign 8
count:
    .quad   100000
ready:
    .long   0

    .section .rodata
leader:
    .asciz  "Hello from \033[93;1mmain!\033[0m\n"
first:
    .asciz  "Hello from \033[91;1mthread 1!!\033[0m\n"
second:
    .asciz  "Hello from \033[96;1mthread 2!!\033[0m\n"

    .section .text
    .p2align 2
# Linux entry. Each thread reserves its first line before publishing
# its arrival. The barrier keeps any one thread from taking all lines.
    .global _start
    .type   _start, @function
_start:
    lla     a0, threadfn1
    call    thread_create
    bltz    a0, .Lbad
    lla     a0, threadfn2
    call    thread_create
    bltz    a0, .Lbad
    lla     s1, leader
    j       .Lstart
threadfn1:
    lla     s1, first
    j       .Lstart
threadfn2:
    lla     s1, second
.Lstart:
    mv      a0, s1
    call    strlen
    mv      s2, a0
    lla     s3, count
    lla     s4, ready
    call    reserve
    li      a0, 1
    amoadd.w.aqrl zero, a0, (s4)    # Publish the reservation to the next arrival
    li      t6, 3
.Lbarrier:
    lw      a0, 0(s4)
    bne     a0, t6, .Lbarrier
    fence   r, rw                   # Acquire the completed arrival chain
.Lprint:
    li      a0, STDOUT
    mv      a1, s1
    mv      a2, s2
    call    write_span
    bltz    a0, .Lbad
    call    reserve
    bgez    a0, .Lprint
    mv      a0, zero
    li      a7, SYS_EXIT            # Only this thread has finished
    ecall
.Lbad:
    li      a0, 1
    li      a7, SYS_EXIT_GROUP      # Also terminate any waiting peers
    ecall
    .size   _start, .-_start

# Private leaf. Atomically decrement the aligned budget at s3 and
# return the new value in a0. Clobber a1.
    .type   reserve, @function
reserve:
    li      a1, -1
    amoadd.d a0, a1, (s3)           # Atomic add returns the previous budget
    addi    a0, a0, -1
    ret
    .size   reserve, .-reserve

# thread_create takes a nonreturning entry address in a0. Return TID
# or negative errno in a0 to parent. Clobber a0-a5, a7, t0 and t6. Both stacks
# hold a return address in a 16-byte slot for the same final RET.
    .type   thread_create, @function
thread_create:
    addi    sp, sp, -16
    sd      ra, 0(sp)
    mv      t0, a0
    mv      a0, zero
    li      a1, stack_size
    li      a2, prot_rw
    li      a3, map_flags
    li      a4, -1
    mv      a5, zero
    li      a7, SYS_MMAP
    ecall
    bltz    a0, .Lreturn
    li      a1, stack_size-16
    add     a1, a0, a1
    sd      t0, 0(a1)
    li      a0, clone_flags
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
# QEMU user accepts the same flags with shared semaphore undo state.
# This example never creates or operates on a semaphore.
    li      t6, -22
    bne     a0, t6, .Lreturn
    li      a0, clone_flags|0x40000  # Add CLONE_SYSVSEM
    ecall
.Lreturn:
    ld      ra, 0(sp)
    addi    sp, sp, 16
    ret
    .size   thread_create, .-thread_create

    .section .note.GNU-stack,"",@progbits

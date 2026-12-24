// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Share an atomic line budget among three raw Linux threads.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Source http://nullprogram.com/blog/2015/05/15/

    .include "linux.inc"
    .equ    SYS_MMAP, 222
    .equ    SYS_CLONE, 220
    .equ    SYS_EXIT_GROUP, 94
    .equ    stack_size, 4096*1024
    .equ    map_flags, 0x122            // Private, anonymous, grows down
    .equ    prot_rw, 3
    .equ    share, 0xf00                // VM, FS, FILES, SIGHAND
    .equ    clone_flags, share|0x80018000 // IO, THREAD, PARENT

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
// Linux entry. Each thread reserves its first line before publishing
// its arrival. The barrier keeps any one thread from taking all lines.
    .global _start
    .type   _start, %function
_start:
    adr     x0, threadfn1
    bl      thread_create
    tbnz    x0, #63, .Lbad
    adr     x0, threadfn2
    bl      thread_create
    tbnz    x0, #63, .Lbad
    adr     x19, leader
    b       .Lstart
threadfn1:
    adr     x19, first
    b       .Lstart
threadfn2:
    adr     x19, second
.Lstart:
    mov     x0, x19
    bl      strlen
    mov     x20, x0
    adr     x21, count
    adr     x22, ready
    bl      reserve
.Larrive:
    ldaxr   w0, [x22]
    add     w0, w0, #1
    stlxr   w1, w0, [x22]
    cbnz    w1, .Larrive
.Lbarrier:
    ldar    w0, [x22]
    cmp     w0, #3
    b.eq    .Lprint
    yield
    b       .Lbarrier
.Lprint:
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, x20
    bl      write_span
    tbnz    x0, #63, .Lbad
    bl      reserve
    tbz     x0, #63, .Lprint
    mov     w0, wzr
    mov     x8, #SYS_EXIT           // Only this thread has finished
    svc     #0
.Lbad:
    mov     w0, #1
    mov     x8, #SYS_EXIT_GROUP     // Also terminate any waiting peers
    svc     #0
    .size   _start, .-_start

// Private leaf. Atomically decrement the aligned budget at x21 and
// return the new value in x0. Retry lost reservations. Clobber w1.
    .type   reserve, %function
reserve:
    ldxr    x0, [x21]
    sub     x0, x0, #1
    stxr    w1, x0, [x21]
    cbnz    w1, reserve
    ret
    .size   reserve, .-reserve

// thread_create takes a nonreturning entry address in x0. Return TID
// or negative errno in x0 to parent. Clobber x0-x5, x8-x9 and flags. Both stacks
// hold a return address in a 16-byte slot for the same final RET.
    .type   thread_create, %function
thread_create:
    str     x30, [sp, #-16]!
    mov     x9, x0
    mov     x0, xzr
    mov     x1, #stack_size
    mov     x2, #prot_rw
    mov     x3, #map_flags
    mov     x4, #-1
    mov     x5, xzr
    mov     x8, #SYS_MMAP
    svc     #0
    tbnz    x0, #63, .Lreturn
    add     x1, x0, #stack_size
    str     x9, [x1, #-16]!
    mov     w0, #clone_flags & 0xffff
    movk    w0, #clone_flags >> 16, lsl #16
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    // QEMU user accepts the same flags with shared semaphore undo state.
    // This example never creates or operates on a semaphore.
    cmn     x0, #22                 // EINVAL before creating a thread
    b.ne    .Lreturn
    mov     w0, #clone_flags & 0xffff
    movk    w0, #(clone_flags >> 16) | 4, lsl #16    // Add CLONE_SYSVSEM
    svc     #0
.Lreturn:
    ldr     x30, [sp], #16
    ret
    .size   thread_create, .-thread_create

    .section .note.GNU-stack,"",%progbits

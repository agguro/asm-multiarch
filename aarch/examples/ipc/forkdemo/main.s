// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Animate three independent counters with fork and wait4.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    SYS_GETPID, 172
    .equ    SYS_NANOSLEEP, 101

    .section .rodata
clear:
    .ascii  "\033[H\033[2J\033[?25l"
    .equ    clear_len, .-clear
waiting:
    .ascii  "\033[H\033[30C(waiting for children to finish)\033[H"
    .equ    waiting_len, .-waiting
finished:
    .ascii  "\033[H\033[30CAll children are done, program terminated.\033[H\033[3B\033[?25h"
    .equ    finished_len, .-finished
error:
    .ascii  "\033[?25hAn error occurred\n"
    .equ    error_len, .-error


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
    .equ    line_len, .-Parent-text
    .equ    digit, text+line_len-7
    .balign 8
Child1:
    process Child1, 1, 21, 0, 500000000, 1000000
    .balign 8
Child2:
    process Child2, 2, 15, 2, 0, 4000000

    .section .bss
remaining:
    .skip   16

    .section .text
    .p2align 2
    .macro  message label
    adr     x1, \label
    mov     x2, #\label\()_len
    mov     x0, #STDOUT
    bl      write_span
    .endm

    .macro  spawn record
    adr     x19, \record
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfailed
    cbz     x0, .Lchild
    add     x21, x21, #1
    .endm

// Linux entry. Only the parent creates children. Keep track of successful
// clones in x21 so even a failed second clone leaves no child to reap.
    .global _start
    .type   _start, %function
_start:
    mov     x20, #delay
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lbegin
    ldr     x1, [sp, #16]
    ldrb    w0, [x1]
    cmp     w0, #'-'
    b.ne    .Lbegin
    ldrb    w0, [x1, #1]
    cmp     w0, #'f'
    b.ne    .Lbegin
    ldrb    w0, [x1, #2]
    cbnz    w0, .Lbegin
    mov     x20, #fast_delay
.Lbegin:
    mov     x21, xzr
    mov     w22, wzr
    message clear
    tbnz    x0, #63, .Lerror
    spawn   Child1
    spawn   Child2
    adr     x19, Parent
    bl      counter
    cbnz    x0, .Lfailed
    message waiting
    tbz     x0, #63, .Lwait
.Lfailed:
    mov     w22, #1
.Lwait:
    cbz     x21, .Lcheck
    mov     x0, #-1
    bl      wait_child
    tbnz    x0, #63, .Lerror
    orr     w22, w22, w1
    sub     x21, x21, #1
    b       .Lwait
.Lcheck:
    cbnz    w22, .Lerror
    message finished
    tbnz    x0, #63, .Lerror
    mov     w0, wzr
    b       .Lexit
.Lchild:
    bl      counter
    b       .Lexit
.Lerror:
    message error
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private counter reads record x19 and interval offset x20. Update its
// PID and digit in private memory. Return 0 or 1, clobber volatile registers.
    .type   counter, %function
counter:
    stp     x23, x30, [sp, #-16]!
    mov     x8, #SYS_GETPID
    svc     #0
    add     x1, x19, #digit-2
    mov     x2, #10
.Ldecimal:
    udiv    x3, x0, x2
    msub    x4, x3, x2, x0
    add     w4, w4, #'0'
    strb    w4, [x1, #-1]!          // Fill the PID field from the right
    mov     x0, x3
    cbnz    x0, .Ldecimal
    ldr     x23, [x19, #iterations]
.Ltick:
    add     x1, x19, #text
    mov     x2, #line_len
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    cbz     x23, .Lok
    add     x0, x19, x20
.Lsleep:
    adr     x1, remaining
    mov     x8, #SYS_NANOSLEEP
    svc     #0
    cmn     x0, #EINTR
    b.ne    .Lawake
    mov     x0, x1
    b       .Lsleep
.Lawake:
    tbnz    x0, #63, .Lbad
    ldrb    w0, [x19, #digit]
    eor     w0, w0, #1
    strb    w0, [x19, #digit]
    subs    x23, x23, #1
    b.ne    .Ltick
    mov     w0, #0x6f64
    movk    w0, #0x656e, lsl #16    // Little-endian "done"
    stur    w0, [x19, #digit]
    b       .Ltick
.Lbad:
    mov     w0, #1
    b       .Lreturn
.Lok:
    mov     w0, wzr
.Lreturn:
    ldp     x23, x30, [sp], #16
    ret
    .size   counter, .-counter

    .section .note.GNU-stack,"",%progbits

// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Report both process IDs and an interactive child exit status.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. Original 64-bit version 24 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    SYS_GETPID, 172
    .equ    SYS_GETPPID, 173

    .section .data
parent:
    .ascii  "PARENT: This is the parent process!\nPARENT: My PID is "
    .equ    parent_len, .-parent
    .skip   21
offspring:
    .ascii  "PARENT: My child's PID is "
    .equ    offspring_len, .-offspring
    .skip   21
waiting:
    .ascii  "PARENT: I'm now waiting for my child to exit()...\n"
    .equ    waiting_len, .-waiting
status:
    .ascii  "PARENT: My child's exit status is: "
    .equ    status_len, .-status
    .skip   21
farewell:
    .ascii  "PARENT: I'm outta here!\n"
    .equ    farewell_len, .-farewell
child:
    .ascii  " CHILD: This is the child process!\n CHILD: My PID is "
    .equ    child_len, .-child
    .skip   21
ancestor:
    .ascii  " CHILD: My parent's PID is "
    .equ    ancestor_len, .-ancestor
    .skip   21
prompt:
    .ascii  " CHILD: Enter my exit status (make it small 0-255): "
    .equ    prompt_len, .-prompt
bye:
    .ascii  " CHILD: I'm outta here!\n"
    .equ    bye_len, .-bye
fork_error:
    .ascii  "Fork error\n"
    .equ    fork_error_len, .-fork_error
wait_error:
    .ascii  "Wait4 error\n"
    .equ    wait_error_len, .-wait_error
input:
    .byte   0

    .macro  show label, number=0
    adr     x1, \label
    mov     x2, #\label\()_len
    .if     \number
    bl      decimal_line
    .endif
    mov     x0, #STDOUT
    bl      write_span
    tbz     x0, #63, .Lok\@
    mov     w20, #1                 // Remember output failure until reaping
.Lok\@:
    .endm

    .section .text
    .p2align 2
// Linux entry without arguments. Keep child PID in x19 in the parent.
// The child uses w19 as an accumulator for the requested exit status.
    .global _start
    .type   _start, %function
_start:
    mov     w20, wzr
    mov     x0, #SIGCHLD
    mov     x1, xzr
    mov     x2, xzr
    mov     x3, xzr
    mov     x4, xzr
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfork_error
    cbz     x0, .Lchild
    mov     x19, x0
    mov     x8, #SYS_GETPID
    svc     #0
    show    parent, 1
    mov     x0, x19
    show    offspring, 1
    show    waiting
    mov     x0, x19
    bl      wait_child
    tbnz    x0, #63, .Lwait_error
    tst     w1, #127
    b.ne    .Lwait_error
    ubfx    w0, w1, #8, #8
    show    status, 1
    show    farewell
    mov     w0, w20
    b       .Lexit
.Lchild:
    mov     x8, #SYS_GETPID
    svc     #0
    show    child, 1
    mov     x8, #SYS_GETPPID
    svc     #0
    show    ancestor, 1
    show    prompt
    cbnz    w20, .Lbad
    mov     w19, wzr
    mov     w21, #3
    adr     x1, input
.Lread:
    mov     x0, #STDIN
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lbad
    cbz     x0, .Ldone
    ldrb    w0, [x1]
    cmp     w0, #10
    b.eq    .Ldone
    cbz     w21, .Lread             // Drain to LF or EOF
    cbz     w0, .Ldrain
    lsl     w2, w19, #1
    add     w2, w2, w19, lsl #3     // Multiply by ten with two shifts
    and     w0, w0, #15             // Keep the low nibble even for letters
    add     w19, w2, w0
    uxtb    w19, w19
    sub     w21, w21, #1
    b       .Lread
.Ldrain:
    mov     w21, wzr
    b       .Lread
.Ldone:
    show    bye
    mov     w0, w19
    b       .Lexit
.Lfork_error:
    show    fork_error
    b       .Lbad
.Lwait_error:
    show    wait_error
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

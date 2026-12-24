@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Linux ARM EABI harness for qemu-arm ONLY. Never flash this.
@ Calls the real M4 parser and primitives with emulated SDRAM.
@ stdout: status byte per argv command; then 768000 RGB565 bytes.
@ ============================================================
.include "include/cortex.m4.inc"
.include "include/draw.inc"

.equ SYS_exit,       1
.equ SYS_write,      4
.equ SYS_mmap2,    192
.equ TEST_FB, 0x60000000

.section .text.harness, "ax", %progbits
.global _start
.type _start, %function
.thumb_func
_start:
    ldr     r8, [sp]             @ argc
    cmp     r8, #3
    blo     .Lfail
    add     r9, sp, #4           @ argv
    ldr     r6, [r9, #4]
    ldrb    r6, [r6]
    cmp     r6, #'4'
    ite     eq
    moveq.w r10, #480
    movne.w r10, #800

    ldr     r0, =DRAW_MAILBOX
    mov.w   r1, #4096
    bl      map_fixed
    ldr     r0, =TEST_FB
    ldr     r1, =DRAW_FRAME
    adds    r1, #4               @ trailing guard
    bl      map_fixed
    ldr     r4, =DRAW_MAILBOX
    ldr     r5, =TEST_FB
    str     r5, [r4, #DRAW_FB]
    str     r10, [r4, #DRAW_WIDTH]
    cmp     r10, #480
    ite     eq
    moveq.w r1, #800
    movne.w r1, #480
    str     r1, [r4, #DRAW_HEIGHT]

    mov     r0, r5
    ldr     r1, =DRAW_FRAME
    add     r1, r1, r0
    ldr     r2, =0x12341234
.Linit:
    str     r2, [r0], #4
    cmp     r0, r1
    blo     .Linit
    ldr     r2, =0xa5a5a5a5
    str     r2, [r1]
    add     r9, r9, #8
    sub     r8, r8, #2
.Lcommand:
    ldr     r0, [r9], #4
    bl      draw_command
    ldr     r1, =status
    strb    r0, [r1]
    movs    r2, #1
    bl      write_all
    subs    r8, #1
    bne     .Lcommand
    ldr     r2, =DRAW_FRAME
    ldr     r0, [r5, r2]
    ldr     r1, =0xa5a5a5a5
    cmp     r0, r1
    bne     .Lfail
    mov     r1, r5
    bl      write_all
    movs    r0, #0
    b       .Lexit
.Lfail:
    movs    r0, #1
.Lexit:
    movs    r7, #SYS_exit
    svc     #0
.size _start, .-_start
.ltorg

@ r0=address, r1=size, assert Linux mmap2 fixed success.
.type map_fixed, %function
.thumb_func
map_fixed:
    push    {r4-r7, r12, lr}
    mov     r6, r0
    movs    r2, #3               @ PROT_READ | PROT_WRITE
    movs    r3, #0x32            @ PRIVATE | FIXED | ANONYMOUS
    mvn     r4, #0
    movs    r5, #0
    movs    r7, #SYS_mmap2
    svc     #0
    cmp     r0, r6
    bne     .Lfail
    pop     {r4-r7, r12, pc}
.size map_fixed, .-map_fixed

@ r1=buffer, r2=length; retry partial stdout writes.
.type write_all, %function
.thumb_func
write_all:
    push    {r4-r7, r12, lr}
    mov     r4, r1
    mov     r5, r2
.Lwrite:
    movs    r0, #1
    mov     r1, r4
    mov     r2, r5
    movs    r7, #SYS_write
    svc     #0
    cmp     r0, #0
    ble     .Lfail
    add     r4, r4, r0
    subs    r5, r5, r0
    bne     .Lwrite
    pop     {r4-r7, r12, pc}
.size write_all, .-write_all

.section .bss.harness, "aw", %nobits
status: .space 1

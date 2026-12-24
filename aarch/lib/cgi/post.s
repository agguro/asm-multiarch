// =============================================================================
// Project:      asm-linux-maintenance
// File:         post.s
// Description:  Read exactly CONTENT_LENGTH bytes into private break storage.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .rodata
method_key:
    .ascii  "REQUEST_METHOD="
    .equ    METHOD_LEN, .-method_key
length_key:
    .ascii  "CONTENT_LENGTH="
    .equ    LENGTH_LEN, .-length_key
post:
    .asciz  "POST"

    .section .text
    .p2align 2

// cgi_read_post takes envp in x0, unsigned byte limit w1 and a nonzero
// w2 to require POST. Return w0=1 for wrong method, 2 above limit, 3 on
// other errors. On success w0=0, x1=body, x2=size, x3=borrowed length text.
// Four writable zero bytes follow the body. The caller must exclusively
// own brk and restore it to x1. Clobbers volatile registers and NZCV.
    .global cgi_read_post
    .type   cgi_read_post, %function
cgi_read_post:
    .cfi_startproc
    stp     x29, x30, [sp, #-32]!
    .cfi_def_cfa_offset 32
    .cfi_offset x29, -32
    .cfi_offset x30, -24
    mov     x29, sp
    str     x0, [sp, #16]
    str     w1, [sp, #24]
    cbz     w2, .Lsize
    adr     x1, method_key
    mov     x2, #METHOD_LEN
    bl      cgi_lookup
    cbz     x0, .Lskip
    adr     x1, post
.Lmethod:
    ldrb    w2, [x0], #1
    ldrb    w3, [x1], #1
    cmp     w2, w3
    b.ne    .Lskip
    cbnz    w2, .Lmethod            // Match the terminator as well
.Lsize:
    ldr     x0, [sp, #16]
    adr     x1, length_key
    mov     x2, #LENGTH_LEN
    bl      cgi_lookup
    cbz     x0, .Lbad
    mov     x3, x0
    ldr     w4, [sp, #24]
    mov     x5, xzr
    mov     x6, #10
.Ldigit:
    ldrb    w7, [x0], #1
    sub     w7, w7, #'0'
    cmp     w7, #9
    b.hi    .Lbad                   // Includes empty text
    madd    x5, x5, x6, x7          // Previous value bounded by UINT32_MAX
    cmp     x5, x4
    b.hi    .Llarge
    ldrb    w7, [x0]
    cbnz    w7, .Ldigit

    mov     x0, xzr
    mov     x8, #SYS_BRK
    svc     #0
    mov     x4, x0
    add     x6, x5, #4
    adds    x6, x4, x6
    b.cs    .Lbad
    mov     x0, x6
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x6
    b.ne    .Lbad
    mov     x1, x4
    mov     x2, x5
.Lread:
    cbz     x2, .Lready
    mov     x0, #STDIN
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    cmp     x0, #0
    b.le    .Lshort
    add     x1, x1, x0
    sub     x2, x2, x0
    b       .Lread
.Lready:
    str     wzr, [x1]               // Ordinary memory allows unaligned stores
    mov     x1, x4
    mov     x2, x5
    mov     w0, wzr
    b       .Ldone
.Lshort:
    mov     x0, x4
    mov     x8, #SYS_BRK
    svc     #0
.Lbad:
    mov     w0, #3
    b       .Ldone
.Lskip:
    mov     w0, #1
    b       .Ldone
.Llarge:
    mov     w0, #2
.Ldone:
    ldp     x29, x30, [sp], #32
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   cgi_read_post, .-cgi_read_post

    .section .note.GNU-stack,"",%progbits

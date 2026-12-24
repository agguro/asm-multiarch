// =============================================================================
// Project:      asm-linux-maintenance
// File:         output_test.s
// Description:  Exercise descriptor I/O with private pipes and byte arrays.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    EBADF, 9
    .equ    EAGAIN, 11
    .equ    INVALID_FD, -1
    .equ    PAYLOAD, 8192
    .section .rodata
message:
    .asciz  "abc\0ignore"
binary:
    .ascii  "a\0b"
payload:
    .fill   PAYLOAD, 1, 0x5a

    .section .text
    .p2align 2

// Process entry. The harness supplies a 4096-byte nonblocking stdout pipe.
// One extra argument selects partial write, two select record input. Exit 1 on any discrepancy.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #4
    b.eq    .Larray
    cmp     x0, #3
    b.eq    .Linput
    cmp     x0, #1
    b.ne    .Lpartial
    mov     w0, #STDOUT
    adr     x1, message
    bl      print_stringz
    cmp     x0, #4
    b.eq    .Larray
    cmp     x0, #3
    b.ne    .Lfail
    mov     w0, #STDOUT
    adr     x1, binary
    mov     x2, #3
    bl      write_span
    cmp     x0, #4
    b.eq    .Larray
    cmp     x0, #3
    b.ne    .Lfail
    mov     w0, #INVALID_FD
    mov     x1, xzr
    mov     x2, xzr
    bl      write_span
    cbnz    x0, .Lfail
    mov     w0, #INVALID_FD
    adr     x1, message
    add     x1, x1, #3
    bl      print_stringz
    cbnz    x0, .Lfail
    mov     w0, #INVALID_FD
    adr     x1, message
    bl      print_stringz
    cmn     x0, #EBADF
    b.ne    .Lfail
    mov     w0, #INVALID_FD
    adr     x1, binary
    mov     x2, #1
    bl      write_span
    cmn     x0, #EBADF
    b.ne    .Lfail
    b       .Lpass
.Larray:
    // Three extra arguments select a 16-byte count/wrap header and
    // all unsigned byte values. Check empty and invalid descriptors too.
    sub     sp, sp, #272
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #272
    bl      read_exact
    cbnz    x0, .Lfail
    mov     w0, #INVALID_FD
    mov     x1, #0
    mov     x2, #0
    mov     x3, #3
    bl      print_uint8array
    cbnz    x0, .Lfail
    mov     w0, #INVALID_FD
    add     x1, sp, #16
    mov     x2, #2
    mov     x3, #1
    bl      print_uint8array
    cmn     x0, #EBADF
    b.ne    .Lfail
    mov     w0, #STDOUT
    add     x1, sp, #16
    ldp     x2, x3, [sp]
    cmp     x2, #256
    b.hi    .Lfail
    bl      print_uint8array
    cbnz    x0, .Lfail
    b       .Lpass
.Linput:
    // The harness supplies a full record or a short prefix ending at EOF.
    mov     w0, #INVALID_FD
    mov     x1, sp
    mov     x2, xzr
    bl      read_exact
    cbnz    x0, .Lfail
    mov     w0, #INVALID_FD
    mov     x2, #1
    bl      read_exact
    cmn     x0, #EBADF
    b.ne    .Lfail
    sub     sp, sp, #PAYLOAD
    mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #PAYLOAD
    bl      read_exact
    cmp     x2, #0
    cset    x3, ne
    cmp     x0, x3
    b.ne    .Lfail
    add     x3, x1, x2
    add     x4, sp, #PAYLOAD
    cmp     x3, x4
    b.ne    .Lfail
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x3, #PAYLOAD
    sub     x2, x3, x2
    bl      write_span
    tbnz    x0, #63, .Lfail
    b       .Lpass
.Lpartial:
    mov     w0, #STDOUT
    adr     x1, payload
    mov     x2, #PAYLOAD
    bl      write_span
    cmn     x0, #EAGAIN             // The prefix filled the pipe
    b.ne    .Lfail
.Lpass:
    mov     x0, #0
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

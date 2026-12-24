// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Read one fixed PNG completely before sending CGI headers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .equ    SYS_BRK, 214
    .equ    STDERR, 2

    .section .bss
    .balign 8
metadata:
    .skip   STAT_BYTES

    .macro  filename
    .ifdef  SUBDIRECTORY
    .ascii  "downloads/"
    .endif
    .ascii  "logo.png"
    .endm

    .section .rodata
path:
    filename
    .byte   0
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"logo.png\"\n\n"
    .equ    header_len, .-header
missing:
    .ascii  "Content-type: text/html\n\n<span>the file was not found</span>\n"
    .equ    missing_len, .-missing
diagnostic:
    .ascii  "[downloadfile] $[CGIROOT]/"
    filename
    .ascii  " not found error\n"
    .equ    diagnostic_len, .-diagnostic
memory:
    .ascii  "[downloadfile error] out of memory error\n"
    .equ    memory_len, .-memory
failed:
    .ascii  "Content-type: text/html\n\nError 500: Internal Server Error\n"
    .equ    failed_len, .-failed
read_error:
    .ascii  "[downloadfile error] incomplete file\n"
    .equ    read_error_len, .-read_error

    .macro  send label, descriptor
    mov     x0, #\descriptor
    adr     x1, \label
    mov     x2, #\label\()_len
    bl      write_span
    .endm

    .section .text
    .p2align 2

// Process entry, no arguments. x19 holds the descriptor, x20 the size,
// x21 the original private break and x22 the exit status. Only a complete
// read and successful output return zero. Caller controls the working directory.
    .global _start
    .type   _start, %function
_start:
    mov     x22, #1
    mov     x0, #AT_FDCWD
    adr     x1, path
    mov     x2, #O_NOFOLLOW|O_NONBLOCK
    orr     x2, x2, #O_CLOEXEC
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lmissing
    mov     x19, x0
    adr     x1, metadata
    mov     x8, #SYS_FSTAT
    svc     #0
    cbnz    x0, .Lreject
    ldr     w2, [x1, #STAT_MODE]
    and     w2, w2, #S_IFMT
    mov     w3, #S_IFREG
    cmp     w2, w3
    b.ne    .Lreject
    ldr     x20, [x1, #STAT_SIZE]
    tbnz    x20, #63, .Lreject

    mov     x0, xzr
    mov     x8, #SYS_BRK
    svc     #0
    mov     x21, x0
    adds    x3, x21, x20
    b.cs    .Lmemory
    mov     x0, x3
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x3
    b.ne    .Lmemory
    mov     x1, x21
    mov     x2, x20
.Lread:
    cbz     x2, .Lcomplete
    mov     x0, x19
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    cmp     x0, #0
    b.le    .Lshort                 // Never send an uninitialized suffix
    add     x1, x1, x0
    sub     x2, x2, x0
    b       .Lread
.Lcomplete:
    bl      .Lclose
    cbnz    x0, .Lincomplete
    send    header, STDOUT
    tbnz    x0, #63, .Lrelease
    mov     x0, #STDOUT
    mov     x1, x21
    mov     x2, x20
    bl      write_span
    lsr     x22, x0, #63
    b       .Lrelease
.Lshort:
    bl      .Lclose
.Lincomplete:
    send    read_error, STDERR
    send    failed, STDOUT
.Lrelease:
    mov     x0, x21
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x21
    csinc   x22, x22, xzr, eq
    b       .Lexit
.Lmemory:
    bl      .Lclose
    send    memory, STDERR
    send    failed, STDOUT
    b       .Lrelease
.Lreject:
    bl      .Lclose
.Lmissing:
    send    diagnostic, STDERR
    send    missing, STDOUT
.Lexit:
    mov     x0, x22
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private close of x19. Return Linux status in x0 and clobber x8.
    .type   .Lclose, %function
.Lclose:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    ret
    .size   .Lclose, .-.Lclose

    .section .note.GNU-stack,"",%progbits

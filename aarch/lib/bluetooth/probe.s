// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Round-trip synthetic address strings without opening sockets.
// Memory Layout:
//   Each 48-byte input has 20 text bytes and guarded 8 and 20 byte buffers.
//   Return one status word and both guarded buffers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    RECORD, 48
    .equ    STATUS, 16
    .equ    BINARY, 21
    .equ    TEXT, 29
    .section .bss
    .balign 4
record:
    .skip   RECORD

    .section .text
    .p2align 2

// Process entry. Read regular file records until EOF, exiting 1 for any
// short transfer or I/O error. Preserve the record address in x19.
    .global _start
    .type   _start, %function
_start:
    adr     x19, record
.Lread:
    mov     x0, #STDIN
    mov     x1, x19
    mov     x2, #RECORD
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #RECORD
    b.ne    .Lerror
    add     x0, x19, #BINARY
    mov     x1, x19
    bl      parse_bdaddr
    str     w0, [x19, #STATUS]
    cbnz    w0, .Lsend
    add     x0, x19, #TEXT
    add     x1, x19, #BINARY
    bl      format_bdaddr
.Lsend:
    mov     x0, #STDOUT
    add     x1, x19, #STATUS
    mov     x2, #RECORD-STATUS
    bl      write_span
    cmp     x0, #RECORD-STATUS
    b.eq    .Lread
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

// =============================================================================
// Project:      asm-linux-maintenance
// File:         key_wait.inc
// Description:  Wait for input without echo and restore terminal state on exit.
//               WAIT_ENTER selects LF. KEY_FILTER supplies a chunk consumer.
// Memory Layout:
//   Each kernel termios has four words, a line byte and 19 control bytes.
//   Keep separate saved and editable copies, followed by a bounded read span.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_IOCTL, 29
    .equ    TCGETS, 0x5401
    .equ    TCSETS, 0x5402
    .equ    ENOTTY, 25
    .equ    LFLAG, 12
    .equ    ICANON, 2
    .equ    ECHO, 8
    .equ    ECHONL, 64
    .equ    VTIME_OFFSET, 22
    .equ    VMIN_OFFSET, 23
    .equ    IMAGE_SIZE, 36
    .ifdef  KEY_FILTER
    .equ    READ_SIZE, 16 + 48 * ARCHIVE
    .else
    .equ    READ_SIZE, 1 + 4 * ARCHIVE
    .endif

    .section .bss
    .balign 4
.Lsaved:
    .skip   IMAGE_SIZE
.Ltemporary:
    .skip   IMAGE_SIZE
.Lkeys:
    .skip   READ_SIZE

    .section .rodata
.Lsignals:
    .byte   1, 2, 3, 13, 15, 20, 0  // HUP, INT, QUIT, PIPE, TERM, TSTP
.Lending:
    .byte   10
    .ifndef KEY_FILTER
    .if     ARCHIVE && !WAIT_ENTER
    .zero   4                       // Preserve the five-byte ending
    .endif
    .endif
    .equ    END_SIZE, .-.Lending

    .section .text
    .p2align 2
// Linux entry. Exit 0 after matching input or 1 on error. Keep x19 set
// whenever a restore is due. Pipes and regular files bypass configuration.
    .global _start
    .type   _start, %function
_start:
    mov     w19, #0
    mov     w1, #TCGETS
    adr     x2, .Lsaved
    bl      .Lterminal
    cmn     x0, #ENOTTY
    b.eq    .Lprompt
    cbnz    x0, .Lfailure
    adr     x20, .Lsignals
.Linstall:
    ldrb    w0, [x20], #1
    cbz     w0, .Lconfigure
    adr     x1, .Linterrupted
    mov     x2, #0
    bl      install_signal
    cbnz    x0, .Lfailure
    b       .Linstall
.Lconfigure:
    adr     x9, .Lsaved
    adr     x2, .Ltemporary
    mov     x10, #0
.Lcopy:
    ldr     w11, [x9, x10]
    str     w11, [x2, x10]
    add     x10, x10, #4
    cmp     x10, #IMAGE_SIZE
    b.lo    .Lcopy
    ldr     w9, [x2, #LFLAG]
    mov     w10, #(ICANON | ECHO | ECHONL)
    bic     w9, w9, w10
    str     w9, [x2, #LFLAG]
    mov     w19, #1
    strb    w19, [x2, #VMIN_OFFSET]
    strb    wzr, [x2, #VTIME_OFFSET]
    mov     w1, #TCSETS
    bl      .Lterminal
    cbnz    x0, .Lrestore_error

.Lprompt:
    mov     w0, #STDOUT
    adr     x1, prompt
    mov     x2, #prompt_size
    bl      write_span
    tbnz    x0, #63, .Lrestore_error
.Lread:
    mov     w0, #STDIN
    adr     x1, .Lkeys
    mov     x2, #READ_SIZE
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lrestore_error
    .ifdef  KEY_FILTER
    cbz     x0, .Lsuccess
    consume_keys
    .else
    cbz     x0, .Lrestore_error
    .if     WAIT_ENTER
.Lscan:
    ldrb    w9, [x1], #1            // A pasted LF can follow other bytes
    cmp     w9, #10
    b.eq    .Lsuccess
    subs    x0, x0, #1
    b.ne    .Lscan
    b       .Lread
    .endif
    .endif

.Lsuccess:
    mov     w20, #0
    b       .Lrestore
.Lrestore_error:
    mov     w20, #1
.Lrestore:
    cbz     w19, .Lresult
    mov     w1, #TCSETS
    adr     x2, .Lsaved
    bl      .Lterminal
    cbnz    x0, .Lfailure
.Lresult:
    cbnz    w20, .Lfailure
    mov     w0, #STDOUT
    adr     x1, .Lending
    mov     x2, #END_SIZE
    bl      write_span
    lsr     x0, x0, #63
    b       .Lexit
.Lfailure:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Input w1 ioctl request and x2 termios buffer. Return zero or negative
// errno in x0. Retry EINTR. Clobber x8 and NZCV.
    .type   .Lterminal, %function
.Lterminal:
    mov     w0, #STDIN
    mov     x8, #SYS_IOCTL
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lterminal
    ret
    .size   .Lterminal, .-.Lterminal

// Signal number in w0. Attempt restoration and exit without resuming input.
    .type   .Linterrupted, %function
.Linterrupted:
    add     w20, w0, #128
    mov     w1, #TCSETS
    adr     x2, .Lsaved
    bl      .Lterminal
    mov     w0, w20
    b       .Lexit
    .size   .Linterrupted, .-.Linterrupted

    .section .note.GNU-stack,"",%progbits

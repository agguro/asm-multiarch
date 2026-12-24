# =============================================================================
# Project:      asm-linux-maintenance
# File:         key_wait.inc
# Description:  Wait for input without echo and restore terminal state on exit.
#               WAIT_ENTER selects LF. KEY_FILTER supplies a chunk consumer.
# Memory Layout:
#   Each kernel termios has four words, a line byte and 19 control bytes.
#   Keep separate saved and editable copies, followed by a bounded read span.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    .byte   1, 2, 3, 13, 15, 20, 0  # HUP, INT, QUIT, PIPE, TERM, TSTP
.Lending:
    .byte   10
    .ifndef KEY_FILTER
    .if     ARCHIVE && !WAIT_ENTER
    .zero   4                       # Preserve the five-byte ending
    .endif
    .endif
.Lending_end:

    .section .text
    .p2align 2
# Linux entry. Exit 0 after matching input or 1 on error. Keep s1 set
# whenever a restore is due. Pipes and regular files bypass configuration.
    .global _start
    .type   _start, @function
_start:
    li      s1, 0
    li      a1, TCGETS
    lla     a2, .Lsaved
    call    .Lterminal
    li      t6, -ENOTTY
    beq     a0, t6, .Lprompt
    bnez    a0, .Lfailure
    lla     s2, .Lsignals
.Linstall:
    lbu     a0, 0(s2)
    addi    s2, s2, 1
    beqz    a0, .Lconfigure
    lla     a1, .Linterrupted
    li      a2, 0
    call    install_signal
    bnez    a0, .Lfailure
    j       .Linstall
.Lconfigure:
    lla     t0, .Lsaved
    lla     a2, .Ltemporary
    li      t1, 0
.Lcopy:
    add     t3, t0, t1
    lw      t2, 0(t3)
    add     t3, a2, t1
    sw      t2, 0(t3)
    addi    t1, t1, 4
    li      t6, IMAGE_SIZE
    bltu    t1, t6, .Lcopy
    lw      t0, LFLAG(a2)
    li      t1, (ICANON | ECHO | ECHONL)
    not     t1, t1
    and     t0, t0, t1
    sw      t0, LFLAG(a2)
    li      s1, 1
    sb      s1, VMIN_OFFSET(a2)
    sb      zero, VTIME_OFFSET(a2)
    li      a1, TCSETS
    call    .Lterminal
    bnez    a0, .Lrestore_error

.Lprompt:
    li      a0, STDOUT
    lla     a1, prompt
    lla     a2, prompt_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lrestore_error
.Lread:
    li      a0, STDIN
    lla     a1, .Lkeys
    li      a2, READ_SIZE
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lrestore_error
    .ifdef  KEY_FILTER
    beqz    a0, .Lsuccess
    consume_keys
    .else
    beqz    a0, .Lrestore_error
    .if     WAIT_ENTER
.Lscan:
    lbu     t0, 0(a1)
    addi    a1, a1, 1               # A pasted LF can follow other bytes
    li      t6, 10
    beq     t0, t6, .Lsuccess
    addi    a0, a0, -1
    bne     a0, zero, .Lscan
    j       .Lread
    .endif
    .endif

.Lsuccess:
    li      s2, 0
    j       .Lrestore
.Lrestore_error:
    li      s2, 1
.Lrestore:
    beqz    s1, .Lresult
    li      a1, TCSETS
    lla     a2, .Lsaved
    call    .Lterminal
    bnez    a0, .Lfailure
.Lresult:
    bnez    s2, .Lfailure
    li      a0, STDOUT
    lla     a1, .Lending
    lla     a2, .Lending_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
.Lfailure:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Input a1 ioctl request and a2 termios buffer. Return zero or negative
# errno in a0. Retry EINTR. Clobber a7 and t6.
    .type   .Lterminal, @function
.Lterminal:
    li      a0, STDIN
    li      a7, SYS_IOCTL
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lterminal
    ret
    .size   .Lterminal, .-.Lterminal

# Signal number in a0. Attempt restoration and exit without resuming input.
    .type   .Linterrupted, @function
.Linterrupted:
    addi    s2, a0, 128
    li      a1, TCSETS
    lla     a2, .Lsaved
    call    .Lterminal
    mv      a0, s2
    j       .Lexit
    .size   .Linterrupted, .-.Linterrupted

    .section .note.GNU-stack,"",@progbits

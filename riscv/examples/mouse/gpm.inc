# =============================================================================
# Project:      asm-linux-maintenance
# File:         gpm.inc
# Description:  Poll stdin and a local GPM event stream using raw syscalls.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .ifdef  legacy
    .equ    record_size, 26
    .equ    down, 2
    .equ    up, 4
    .else
    .equ    record_size, 28
    .equ    down, 4
    .equ    up, 8
    .endif
    .section .rodata
    .balign 2
fixture:
    .short  1
    .asciz  "./gpm.sock"
fixture_end:
    .balign 2
console:
    .short  1
    .asciz  "/dev/gpmctl"
console_end:
option:
    .asciz  "--console"
error:
    .ascii  "Cannot connect to mouse server\n"
error_end:
    .section .data
    .balign 8
registration:
    .short  65535, 0, 0, 65535      # Event, default and modifier masks
    .long   0, 0                    # PID and automatic console selection
pollfds:
    .long   0
    .short  1, 0
    .long   0
    .short  1, 0
    .section .bss
    .balign 4
event:
    .skip   record_size
key:
    .skip   1

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_PPOLL, 73
    .equ    SYS_GETPID, 172
    .equ    AF_UNIX, 1
    .section .text
    .p2align 2
    .macro  output label, count
    li      a0, STDOUT
    lla     a1, \label
    li      a2, \count
    call    write_span
    bltz    a0, .Lbroken
    .endm

# Default to a fixture socket. Only the exact console option selects
# the system daemon. Reserve s7 for pollfds, s8 for the socket,
# s9 for pending bytes, s10 for exit status and s6 for event.
    .global _start
    .type   _start, @function
_start:
    lla     s1, fixture
    lla     s2, fixture_end
    sub     s2, s2, s1
    ld      t0, 0(sp)
    li      t6, 1
    beq     t0, t6, .Lsocket
    li      t6, 2
    bne     t0, t6, .Lconnect_error
    ld      t0, 16(sp)
    lla     t1, option
.Loption:
    lbu     t2, 0(t0)
    addi    t0, t0, 1
    lbu     t3, 0(t1)
    addi    t1, t1, 1
    bne     t2, t3, .Lconnect_error
    bnez    t2, .Loption
    lla     s1, console
    lla     s2, console_end
    sub     s2, s2, s1
.Lsocket:
    li      a0, AF_UNIX
    li      a1, SOCK_STREAM
    li      a2, 0
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lconnect_error
    lla     s7, pollfds
    mv      s8, a0
    sw      a0, 8(s7)
    mv      a1, s1
    mv      a2, s2
    li      a7, SYS_CONNECT
    ecall
    bnez    a0, .Lconnect_error
    li      a7, SYS_GETPID
    ecall
    lla     a1, registration
    sw      a0, 8(a1)
    mv      a0, s8
    li      a2, 16
    call    write_span
    bltz    a0, .Lconnect_error
    lla     s6, event
    li      s9, 0
    .ifdef  interface
    begin_ui
    .endif
.Lpoll:
    mv      a0, s7
    li      a1, 2
    li      a2, 0
    li      a3, 0
    li      a4, 8
    li      a7, SYS_PPOLL
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lpoll
    bltz    a0, .Lbroken
    lhu     t0, 6(s7)
    beqz    t0, .Lmouse
    li      a0, STDIN
    lla     a1, key
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lpoll
    bltz    a0, .Lbroken
    beqz    a0, .Lquit
    on_key
.Lmouse:
# Read only the outstanding part of a single event so a partial
# record cannot block keyboard service or consume the next one.
    lhu     t0, 14(s7)
    beqz    t0, .Lpoll
    mv      a0, s8
    add     a1, s6, s9
    li      a2, record_size
    sub     a2, a2, s9
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lpoll
    bltz    a0, .Lbroken
    beqz    a0, .Leof
    add     s9, s9, a0
    li      t6, record_size
    bltu    s9, t6, .Lpoll
    li      s9, 0
    on_event
    j       .Lpoll
.Leof:
    bnez    s9, .Lbroken
.Lquit:
    li      s10, 0
    j       .Lclose
.Lbroken:
    li      s10, 1
.Lclose:
    .ifdef  interface
    end_ui
    .endif
    mv      a0, s8
    li      a7, SYS_CLOSE
    ecall
    mv      a0, s10
    j       .Lexit
.Lconnect_error:
    li      a0, 2
    lla     a1, error
    lla     a2, error_end
    sub     a2, a2, a1
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits

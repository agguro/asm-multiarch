// =============================================================================
// Project:      asm-linux-maintenance
// File:         gpm.inc
// Description:  Poll stdin and a local GPM event stream using raw syscalls.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
fixture:
    .short  1
    .asciz  "./gpm.sock"
    .equ    fixture_len, .-fixture
console:
    .short  1
    .asciz  "/dev/gpmctl"
    .equ    console_len, .-console
option:
    .asciz  "--console"
error:
    .ascii  "Cannot connect to mouse server\n"
    .equ    error_len, .-error
    .section .data
    .balign 8
registration:
    .short  65535, 0, 0, 65535          // Event, default and modifier masks
    .long   0, 0                        // PID and automatic console selection
pollfds:
    .long   0
    .short  1, 0
    .long   0
    .short  1, 0
    .section .bss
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
    mov     w0, #STDOUT
    adr     x1, \label
    mov     x2, #\count
    bl      write_span
    tbnz    x0, #63, .Lbroken
    .endm

// Default to a fixture socket. Only the exact console option selects
// the system daemon. Reserve x25 for pollfds, x26 for the socket,
// x27 for pending bytes, x28 for exit status and x24 for event.
    .global _start
    .type   _start, %function
_start:
    adr     x19, fixture
    mov     w20, #fixture_len
    ldr     x9, [sp]
    cmp     x9, #1
    b.eq    .Lsocket
    cmp     x9, #2
    b.ne    .Lconnect_error
    ldr     x9, [sp, #16]
    adr     x10, option
.Loption:
    ldrb    w11, [x9], #1
    ldrb    w12, [x10], #1
    cmp     w11, w12
    b.ne    .Lconnect_error
    cbnz    w11, .Loption
    adr     x19, console
    mov     w20, #console_len
.Lsocket:
    mov     w0, #AF_UNIX
    mov     w1, #SOCK_STREAM
    mov     w2, #0
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lconnect_error
    adr     x25, pollfds
    mov     x26, x0
    str     w0, [x25, #8]
    mov     x1, x19
    mov     w2, w20
    mov     x8, #SYS_CONNECT
    svc     #0
    cbnz    x0, .Lconnect_error
    mov     x8, #SYS_GETPID
    svc     #0
    adr     x1, registration
    str     w0, [x1, #8]
    mov     x0, x26
    mov     x2, #16
    bl      write_span
    tbnz    x0, #63, .Lconnect_error
    adr     x24, event
    mov     x27, #0
    .ifdef  interface
    begin_ui
    .endif
.Lpoll:
    mov     x0, x25
    mov     x1, #2
    mov     x2, #0
    mov     x3, #0
    mov     x4, #8
    mov     x8, #SYS_PPOLL
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lpoll
    tbnz    x0, #63, .Lbroken
    ldrh    w9, [x25, #6]
    cbz     w9, .Lmouse
    mov     w0, #STDIN
    adr     x1, key
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lpoll
    tbnz    x0, #63, .Lbroken
    cbz     x0, .Lquit
    on_key
.Lmouse:
    // Read only the outstanding part of a single event so a partial
    // record cannot block keyboard service or consume the next one.
    ldrh    w9, [x25, #14]
    cbz     w9, .Lpoll
    mov     x0, x26
    add     x1, x24, x27
    mov     x2, #record_size
    sub     x2, x2, x27
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lpoll
    tbnz    x0, #63, .Lbroken
    cbz     x0, .Leof
    add     x27, x27, x0
    cmp     x27, #record_size
    b.lo    .Lpoll
    mov     x27, #0
    on_event
    b       .Lpoll
.Leof:
    cbnz    x27, .Lbroken
.Lquit:
    mov     w28, #0
    b       .Lclose
.Lbroken:
    mov     w28, #1
.Lclose:
    .ifdef  interface
    end_ui
    .endif
    mov     x0, x26
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     w0, w28
    b       .Lexit
.Lconnect_error:
    mov     w0, #2
    adr     x1, error
    mov     x2, #error_len
    bl      write_span
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

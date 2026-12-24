# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Initialize, acquire and remove one local System V semaphore.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# The historical initsem sketch credits W. Richard Stevens, UNIX Network
# Programming, second edition, volume 2, lockvsem.c, page 295.

    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_exit, 60
    .equ    SYS_ioctl, 16
    .equ    TCGETS, 0x5401
    .equ    TCSETS, 0x5402
    .equ    ENOTTY, 25
    .equ    local_flags, 12
    .equ    termios_size, 36
    .equ    SYS_semget, 64
    .equ    SYS_semop, 65
    .equ    SYS_semctl, 66
    .equ    SYS_unlink, 87
    .equ    SYS_nanosleep, 35
    .equ    IPC_STAT, 2
    .equ    IPC_RMID, 0
    .equ    create_exclusive, 03600
    .equ    SEM_UNDO, 0x1000
    .equ    sem_otime, 48
    .equ    EEXIST, 17
    .equ    EINTR, 4
    .equ    nofollow, 0x20000
    .equ    new_file, nofollow+0301     # O_WRONLY | O_CREAT | O_EXCL

    .section .rodata
path:
    .asciz  "./semdemo"
receipt:
    .asciz  ".semdemo.id"
key_error:
    .ascii  "cannot get IPC key from ftok function\n"
    .equ    key_len, .-key_error
get_error:
    .ascii  "cannot get semaphore.\n"
    .equ    get_len, .-get_error
ctl_error:
    .ascii  "ERROR SEMCTL\n"
    .equ    ctl_len, .-ctl_error
    .ifdef  demo
init_error:
    .ascii  "semaphore could not be initialized\n"
    .equ    init_len, .-init_error
op_error:
    .ascii  "sem operation error\n"
    .equ    op_len, .-op_error
prompt:
    .ascii  "Press return to lock: \n"
    .equ    prompt_len, .-prompt
trying:
    .ascii  "Trying to lock...\n"
    .equ    trying_len, .-trying
locked:
    .ascii  "Locked.\nPress return to unlock: \n"
    .equ    locked_len, .-locked
unlocked:
    .ascii  "Unlocked.\n"
    .equ    unlocked_len, .-unlocked
    .balign 8
delay:
    .quad   1, 0
signals:
    .byte   1, 2, 3, 13, 15, 20, 0
initial:
    .short  0, 1, 0                     # Publish readiness without an undo entry
acquire:
    .short  0, -1, SEM_UNDO
release:
    .short  0, 1, SEM_UNDO
    .endif

    .section .bss
    .balign 8
info:
    .skip   104
saved:
    .skip   termios_size
temporary:
    .skip   termios_size
identifier:
    .skip   4
key:
    .skip   1
active:
    .skip   1

    .macro  output label
    movl    $1, %edi
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endm
    .macro  diagnostic label, length
    leaq    \label(%rip), %rsi
    movl    $\length, %edx
    jmp     .Lreport
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    path(%rip), %rdi
    movl    $'J', %esi
    call    ipc_key
    testq   %rax, %rax
    js      .Lkey
    movl    %eax, %r13d
    .ifdef  demo
    # Only an exclusive creator may publish a receipt or initialize the set.
    movl    %eax, %edi
    movl    $1, %esi
    movl    $create_exclusive, %edx
    movl    $SYS_semget, %eax
    syscall
    cmpq    $-EEXIST, %rax
    je      .Lexisting
    testq   %rax, %rax
    js      .Lget
    movl    %eax, %r12d
    movl    %eax, identifier(%rip)
    leaq    receipt(%rip), %rdi
    movl    $new_file, %esi
    movl    $0600, %edx
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lrollback
    movl    %eax, %edi
    leaq    identifier(%rip), %rsi
    movl    $4, %edx
    call    write_span
    movq    %rax, %rbx
    movl    $SYS_close, %eax
    syscall
    testq   %rbx, %rbx
    js      .Ldiscard
    leaq    initial(%rip), %rsi
    call    operate
    js      .Ldiscard
    jmp     .Lready
.Ldiscard:
    call    unlink_receipt
.Lrollback:
    call    remove_set
    jmp     .Linit
.Lexisting:
    .endif
    movl    %r13d, %edi
    movl    $1, %esi
    xorl    %edx, %edx
    movl    $SYS_semget, %eax
    syscall
    testq   %rax, %rax
    js      .Lget
    movl    %eax, %r12d
    .ifdef  demo
    movl    $10, %ebx
.Lpoll:
    movl    %r12d, %edi
    xorl    %esi, %esi
    movl    $IPC_STAT, %edx
    leaq    info(%rip), %r10
    movl    $SYS_semctl, %eax
    syscall
    testq   %rax, %rax
    js      .Lctl
    cmpq    $0, info+sem_otime(%rip)
    jne     .Lvalidate
    decl    %ebx
    jz      .Linit
    leaq    delay(%rip), %rdi
    xorl    %esi, %esi
    movl    $SYS_nanosleep, %eax
    syscall
    jmp     .Lpoll
.Lvalidate:
    .endif
    # ftok is lossy. Refuse an unrelated set even if its key matches.
    leaq    receipt(%rip), %rdi
    movl    $nofollow+0x800, %esi       # Nonblocking if the path is a FIFO
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lget
    movl    %eax, %edi
    leaq    identifier(%rip), %rsi
    movl    $4, %edx
    call    read_exact
    movq    %rax, %rbx
    movl    $SYS_close, %eax
    syscall
    testq   %rbx, %rbx
    jnz     .Lget
    cmpl    identifier(%rip), %r12d
    jne     .Lget
    .ifdef  demo
.Lready:
    # Install cleanup before disabling canonical input or echo.
    leaq    signals(%rip), %r14
.Linstall:
    movzbl  (%r14), %edi
    testl   %edi, %edi
    jz      .Lprompt
    incq    %r14
    leaq    interrupted(%rip), %rsi
    xorl    %edx, %edx
    call    install_signal
    testq   %rax, %rax
    js      .Lbad
    jmp     .Linstall
.Lprompt:
    output  prompt
    call    enter
    output  trying
    leaq    acquire(%rip), %rsi
    call    operate
    js      .Lop
    output  locked
    call    enter
    leaq    release(%rip), %rsi
    call    operate
    js      .Lop
    output  unlocked
    .else
    call    remove_set
    testq   %rax, %rax
    js      .Lctl
    call    unlink_receipt
    testq   %rax, %rax
    js      .Lctl
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
    .ifdef  demo
.Lop:
    diagnostic op_error, op_len
.Linit:
    diagnostic init_error, init_len
    .endif
.Lkey:
    diagnostic key_error, key_len
.Lget:
    diagnostic get_error, get_len
.Lctl:
    diagnostic ctl_error, ctl_len
.Lreport:
    movl    $2, %edi
    call    write_span
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     remove_set
# Input:        r12d = newly created or receipt-verified ID.
# Output:       rax = zero or negative errno.
# Clobbers:     Volatile registers and flags.
    .type   remove_set, @function
remove_set:
    movl    %r12d, %edi
    xorl    %esi, %esi
    movl    $IPC_RMID, %edx
    xorl    %r10d, %r10d
    movl    $SYS_semctl, %eax
    syscall
    ret
    .size   remove_set, .-remove_set

# Function:     unlink_receipt
# Input:        Creator's working directory.
# Output:       rax = zero or negative errno.
# Clobbers:     rax, rcx, rdi, r11, flags.
    .type   unlink_receipt, @function
unlink_receipt:
    leaq    receipt(%rip), %rdi
    movl    $SYS_unlink, %eax
    syscall
    ret
    .size   unlink_receipt, .-unlink_receipt

    .ifdef  demo
# Function:     operate
# Input:        r12d = semaphore ID, rsi = one six-byte struct sembuf.
# Output:       rax = zero or negative errno, SF set on failure.
# Clobbers:     Volatile registers and flags.
    .type   operate, @function
operate:
    movl    %r12d, %edi
    movl    $1, %edx
    movl    $SYS_semop, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      operate
    testq   %rax, %rax
    ret
    .size   operate, .-operate

# Function:     enter
# Input:        Standard input, read through LF.
# Output:       Return on LF, exit on EOF or error (SEM_UNDO releases lock).
# Clobbers:     Volatile registers and flags.
    .type   enter, @function
enter:
    subq    $8, %rsp
    xorl    %edi, %edi
    movl    $TCGETS, %esi
    leaq    saved(%rip), %rdx
    movl    $SYS_ioctl, %eax
    syscall
    cmpq    $-ENOTTY, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lbad
    movq    %rdx, %rsi
    leaq    temporary(%rip), %rdi
    movl    $termios_size, %ecx
    rep movsb
    andl    $~(2|8|64), temporary+local_flags(%rip)
    movb    $0, temporary+22(%rip)      # VTIME
    movb    $1, temporary+23(%rip)      # VMIN
    movb    $1, active(%rip)
    xorl    %edi, %edi
    movl    $TCSETS, %esi
    leaq    temporary(%rip), %rdx
    movl    $SYS_ioctl, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
.Lread:
    xorl    %edi, %edi
    leaq    key(%rip), %rsi
    movl    $1, %edx
    call    read_exact
    testq   %rax, %rax
    jnz     interrupted
    cmpb    $10, key(%rip)
    jne     .Lread
    xorl    %r8d, %r8d
    jmp     .Lrestore
    .size   enter, .-enter

# Function:     interrupted
# Input:        Termination signal, or a failed input operation.
# Output:       Restore the terminal when active and exit with status 1.
# Clobbers:     Volatile registers and flags.
    .type   interrupted, @function
interrupted:
    movl    $1, %r8d
.Lrestore:
    cmpb    $0, active(%rip)
    je      .Lcheck
    xorl    %edi, %edi
    movl    $TCSETS, %esi
    leaq    saved(%rip), %rdx
    movl    $SYS_ioctl, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    movb    $0, active(%rip)
.Lcheck:
    testl   %r8d, %r8d
    jnz     .Lbad
    addq    $8, %rsp
    ret
    .size   interrupted, .-interrupted
    .endif

    .section .note.GNU-stack,"",@progbits

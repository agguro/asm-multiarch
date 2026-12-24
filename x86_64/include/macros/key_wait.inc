# =============================================================================
# Project:      asm-linux-maintenance
# File:         key_wait.inc
# Description:  Process entry for keyboard waits and the hex filter. Each
#               defines prompt and prompt_size. Unless KEY_FILTER supplies a
#               chunk consumer, WAIT_ENTER selects LF or any key. ARCHIVE selects
#               five-byte reads instead of the subtree's single byte.
# Memory Layout:
#   Two Linux kernel termios images hold saved and temporary settings. Unlike
#   libc termios, each contains four words, a line byte and 19 control bytes.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_READ, 0
    .equ    SYS_RT_SIGACTION, 13
    .equ    SYS_IOCTL, 16
    .equ    SYS_EXIT, 60
    .equ    TCGETS, 0x5401
    .equ    TCSETS, 0x5402
    .equ    ENOTTY, 25
    .equ    EINTR, 4
    .equ    LFLAG, 12
    .equ    ICANON, 2
    .equ    ECHO, 8
    .equ    ECHONL, 64
    .equ    VTIME_OFFSET, 22
    .equ    VMIN_OFFSET, 23
    .equ    IMAGE_SIZE, 36
    .ifdef KEY_FILTER
    .equ    READ_SIZE, 16 + 48 * ARCHIVE
    .else
    .equ    READ_SIZE, 1 + 4 * ARCHIVE
    .endif

    .section .bss
    .balign 8
.Lsaved:
    .skip   IMAGE_SIZE
.Ltemporary:
    .skip   IMAGE_SIZE
.Lkeys:
    .skip   READ_SIZE
    .balign 8
.Laction:
    .skip   32                          # Handler, flags, restorer, signal mask

    .section .rodata
.Lsignals:
    .byte   1, 2, 3, 13, 15, 20, 0          # HUP, INT, QUIT, PIPE, TERM, TSTP, sentinel
.Lending:
    .byte   10
    .ifndef KEY_FILTER
    .if ARCHIVE && !WAIT_ENTER
    .zero   4                           # Original five-byte write after clearing
    .endif
    .endif
    .equ    END_SIZE, .-.Lending

    .section .text

# Function:     _start
# Input:        Linux entry with aligned stack and standard descriptors.
# Output:       Exit 0 after the selected input, 1 on premature EOF or I/O error.
# Clobbers:     Process registers and flags. No return. r12 tracks restoration.
    .global _start
    .type   _start, @function
_start:
    xorl    %r12d, %r12d
    movl    $TCGETS, %esi
    leaq    .Lsaved(%rip), %rdx
    call    .Lterminal
    cmpq    $-ENOTTY, %rax
    je      .Lprompt                    # Pipes can use the same read loop
    testq   %rax, %rax
    js      .Lfailure

    # Install nonreturning cleanup handlers before changing the terminal.
    leaq    .Linterrupted(%rip), %rax
    movq    %rax, .Laction(%rip)
    movq    $0x04000000, .Laction+8(%rip)  # AMD64 requires SA_RESTORER
    leaq    .Lrestorer(%rip), %rax
    movq    %rax, .Laction+16(%rip)
    leaq    .Lsignals(%rip), %r13
.Linstall:
    movzbl  (%r13), %edi
    testl   %edi, %edi
    jz      .Lconfigure
    incq    %r13
    leaq    .Laction(%rip), %rsi
    xorl    %edx, %edx
    movl    $8, %r10d                   # Linux kernel sigset size
    movl    $SYS_RT_SIGACTION, %eax
    syscall
    testq   %rax, %rax
    js      .Lfailure
    jmp     .Linstall

.Lconfigure:
    leaq    .Lsaved(%rip), %rsi
    leaq    .Ltemporary(%rip), %rdi
    movl    $IMAGE_SIZE, %ecx
    rep movsb
    leaq    .Ltemporary(%rip), %rdx
    andl    $~(ICANON | ECHO | ECHONL), LFLAG(%rdx)
    movb    $1, VMIN_OFFSET(%rdx)
    movb    $0, VTIME_OFFSET(%rdx)
    movl    $1, %r12d
    movl    $TCSETS, %esi
    call    .Lterminal
    testq   %rax, %rax
    js      .Lrestore_error

.Lprompt:
    movl    $1, %edi
    leaq    prompt(%rip), %rsi
    movl    $prompt_size, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lrestore_error
.Lread:
    movl    $SYS_READ, %eax
    xorl    %edi, %edi
    leaq    .Lkeys(%rip), %rsi
    movl    $READ_SIZE, %edx
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lrestore_error
    .ifdef KEY_FILTER
    jz      .Lsuccess                   # Clean stream EOF ends the filter
    consume_keys
    .else
    jz      .Lrestore_error
    .if WAIT_ENTER
    # Inspect every returned byte. A pasted LF may follow ordinary input.
    movq    %rax, %rcx
    movq    %rsi, %rdi
    movb    $10, %al
    repne scasb
    jne     .Lread
    .endif
    .endif

.Lsuccess:
    xorl    %ebx, %ebx
    jmp     .Lrestore
.Lrestore_error:
    movl    $1, %ebx
.Lrestore:
    testl   %r12d, %r12d
    jz      .Lresult
    movl    $TCSETS, %esi
    leaq    .Lsaved(%rip), %rdx
    call    .Lterminal
    testq   %rax, %rax
    js      .Lfailure
.Lresult:
    testl   %ebx, %ebx
    jnz     .Lfailure
    movl    $1, %edi
    leaq    .Lending(%rip), %rsi
    movl    $END_SIZE, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailure:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

# Function:     .Lterminal
# Input:        esi = ioctl request, rdx = kernel termios pointer for stdin.
# Output:       rax = zero or negative errno. Retry interrupted operations.
# Clobbers:     rdi, rcx, r11, flags.
    .type   .Lterminal, @function
.Lterminal:
    xorl    %edi, %edi
    movl    $SYS_IOCTL, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lterminal
    ret
    .size   .Lterminal, .-.Lterminal

# Function:     .Linterrupted
# Input:        edi = Linux signal number on a signal frame.
# Output:       Best-effort restore, exit 128 + signal. Never resumes the read.
# Clobbers:     All registers and flags are disposable at process termination.
    .type   .Linterrupted, @function
.Linterrupted:
    leal    128(%rdi), %ebx
    subq    $8, %rsp
    movl    $TCSETS, %esi
    leaq    .Lsaved(%rip), %rdx
    call    .Lterminal
    movl    %ebx, %edi
    jmp     .Lexit
    .size   .Linterrupted, .-.Linterrupted

# Signal trampoline required by the kernel ABI even though the handler exits.
.Lrestorer:
    movl    $15, %eax                   # rt_sigreturn
    syscall

    .section .note.GNU-stack,"",@progbits

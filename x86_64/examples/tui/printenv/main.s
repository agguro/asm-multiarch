# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print selected values or all name/value pairs from initial envp.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Attribution:  NASM version Agguro (http://www.linuxnasm.be).
# Original version text: Copyright (C) 2011 Free Software Foundation, Inc.
# Written by David MacKenzie and Richard Mlynarik. GPLv3 or later.
# =============================================================================

    .equ    STDOUT, 1
    .equ    STDERR, 2
    .equ    SYS_exit, 60

    .section .rodata
.Lshort:
    .asciz  "-0"
.Lnull:
    .asciz  "--null"
.Lhelp:
    .asciz  "--help"
.Lversion:
    .asciz  "--version"
.Lend:
    .asciz  "--"
.Lusage:
    .ascii  "Usage: ./printenv [OPTION]... [VARIABLE]...\n"
    .ascii  "Print the values of the specified environment VARIABLE(s).\n"
    .if     ARCHIVE
    .ascii  "If no VARIABLE is specified, print name and value pairs for them all.\n\n"
    .ascii  "-0, --null     end each output line with 0 byte rather than newline\n"
    .ascii  "    --help     display this help and exit\n"
    .asciz  "    --version  output version information and exit\n"
    .else
    .ascii  "\n-0, --null      end each output line with 0 byte rather than newline\n"
    .ascii  "    --help      display this help and exit\n"
    .asciz  "    --version   output version information and exit\n"
    .endif
.Lbanner:
    .if     ARCHIVE
    .ascii  "printenv (NASM http://www.nasm.us) 0.01\n"
    .ascii  "Copyright (C) 2011 Free Software Foundation, Inc.\n"
    .ascii  "License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>.\n"
    .ascii  "This is free software: you are free to change and redistribute it.\n"
    .ascii  "There is NO WARRANTY, to the extent permitted by law.\n\n"
    .ascii  "Written by David MacKenzie and Richard Mlynarik.\n"
    .asciz  "NASM version written by Agguro (http://www.linuxnasm.be).\n"
    .else
    .asciz  "printenv (GAS x86_64) 0.01\nNASM version written by agguro\n"
    .endif
.Linvalid:
    .asciz  "printenv: invalid option '"
.Lhint:
    .asciz  "'\nTry `printenv --help` for more information.\n"

    .section .data
.Ldelimiter:
    .byte   10

    .section .text

# Match an exact option, stopping at NUL even for a short argument.
    .macro option label, action
    movq    (%r12), %rsi
    leaq    \label(%rip), %rdi
1:
    lodsb
    cmpb    (%rdi), %al
    jne     2f
    incq    %rdi
    testb   %al, %al
    jnz     1b
    jmp     \action
2:
    .endm

# Keep the byte-at-a-time and length-based historical paths selectable.
    .macro emit fd
    movl    $\fd, %edi
    .if     ARCHIVE
    call    write_string_bytes
    .else
    call    print_stringz
    .endif
    testq   %rax, %rax
    js      .Lerror
    .endm

# Function:     _start
# Input:        Linux initial stack, options then zero or more variable names.
# Output:       Exit 0 on success, 1 for missing names, 2 for usage/I/O errors.
# Clobbers:     Process state, no caller. rsp stays aligned for all calls.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    cld
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %r13        # First envp pointer follows argv NULL
    leaq    16(%rsp), %r12              # First argument after program name
    xorl    %ebx, %ebx                   # Accumulated missing-name status
    testq   %rax, %rax
    jz      .Lall
.Loptions:
    movq    (%r12), %rsi
    testq   %rsi, %rsi
    jz      .Lall
    cmpb    $'-', (%rsi)
    jne     .Llookup
    option  .Lshort, .Lzero
    option  .Lnull, .Lzero
    option  .Lhelp, .Lshow_help
    option  .Lversion, .Lshow_version
    option  .Lend, .Lstop_options
    leaq    .Linvalid(%rip), %rsi
    emit    STDERR
    movq    (%r12), %rsi
    emit    STDERR
    leaq    .Lhint(%rip), %rsi
    emit    STDERR
    jmp     .Lerror
.Lzero:
    movb    $0, .Ldelimiter(%rip)
    addq    $8, %r12
    jmp     .Loptions
.Lstop_options:
    addq    $8, %r12
    cmpq    $0, (%r12)
    jne     .Llookup
.Lall:
    movq    %r13, %r14
.Lpair:
    movq    (%r14), %rsi
    testq   %rsi, %rsi
    jz      .Lexit
    emit    STDOUT
    call    delimiter
    testq   %rax, %rax
    js      .Lerror
    addq    $8, %r14
    jmp     .Lpair

.Llookup:
    movq    (%r12), %rdi
    .if     ARCHIVE
    xorl    %eax, %eax
    movq    $-1, %rcx
    repne scasb
    notq    %rcx
    leaq    -1(%rcx), %r15
    .else
    call    strlen
    movq    %rax, %r15
    .endif
    testq   %r15, %r15
    jz      .Lmissing
    movq    (%r12), %rdi
    movq    %r15, %rcx
    movb    $'=', %al
    repne scasb                         # Reject requests containing the separator
    je      .Lmissing
    movq    %r13, %r14
.Lsearch:
    movq    (%r14), %rsi
    testq   %rsi, %rsi
    jz      .Lmissing
    addq    $8, %r14
    movq    (%r12), %rdi
    movq    %r15, %rcx
    repe cmpsb                          # A shorter entry mismatches at its NUL
    jne     .Lsearch
    cmpb    $'=', (%rsi)                # Do not accept prefix-only matches
    jne     .Lsearch
    incq    %rsi
    emit    STDOUT
    call    delimiter
    testq   %rax, %rax
    js      .Lerror
    jmp     .Lnext
.Lmissing:
    movl    $1, %ebx
.Lnext:
    addq    $8, %r12
    cmpq    $0, (%r12)
    jne     .Llookup
    jmp     .Lexit
.Lshow_help:
    leaq    .Lusage(%rip), %rsi
    jmp     .Lshow
.Lshow_version:
    leaq    .Lbanner(%rip), %rsi
.Lshow:
    emit    STDOUT
    jmp     .Lexit
.Lerror:
    movl    $2, %ebx
.Lexit:
    movl    %ebx, %edi
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

# Function:     delimiter (private)
# Input:        Process-local separator, newline or zero.
# Output:       rax = one byte written or negative errno.
# Clobbers:     Volatile registers and flags. Tail calls write_span.
    .type   delimiter, @function
delimiter:
    .cfi_startproc
    movl    $STDOUT, %edi
    leaq    .Ldelimiter(%rip), %rsi
    movl    $1, %edx                     # A NUL is data, not an empty string
    jmp     write_span
    .cfi_endproc
    .size   delimiter, .-delimiter

    .section .note.GNU-stack,"",@progbits

# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Decode synthetic inquiry records from a private Unix fixture.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../io.inc"
    .section .rodata
start:
    .ascii  "fixture:results"
    .equ    start_len, .-start
unknown:
    .ascii  "[unknown]"
    .section .bss
devices:
    .skip   96                          # Six bytes per synthetic record, at most 16
line:
    .skip   268                         # Address, two spaces, 248 name bytes and LF

    .macro  dialogue
    send_packet start, start_len
    leaq    devices(%rip), %r13
    xorl    %r14d, %r14d
.Lresults:
    receive
    cmpb    $1, 1(%rsi)
    je      .Lcomplete
    cmpb    $2, 1(%rsi)
    jne     .Lresults
    cmpl    $4, %eax
    jb      .Lfail
    movzbl  3(%rsi), %ecx
    imull   $14, %ecx, %edx
    addl    $4, %edx
    cmpl    %eax, %edx
    jne     .Lfail
    addq    $4, %rsi
.Lentry:
    testl   %ecx, %ecx
    jz      .Lresults
    cmpl    $16, %r14d
    je      .Lresults
    movl    (%rsi), %eax
    movl    %eax, (%r13)
    movw    4(%rsi), %ax
    movw    %ax, 4(%r13)
    addq    $6, %r13
    addq    $14, %rsi
    incl    %r14d
    decl    %ecx
    jmp     .Lentry
.Lcomplete:
    cmpl    $4, %eax
    jne     .Lfail
    cmpb    $0, 3(%rsi)
    jne     .Lfail
    leaq    devices(%rip), %r13
.Lnext:
    testl   %r14d, %r14d
    jz      .Ldone

# Ask the fixture for the matching synthetic name. It receives only the
# six-byte key. There is no radio command or adapter socket.
    movl    %r12d, %edi
    movq    %r13, %rsi
    movl    $6, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
.Lname:
    receive
    cmpb    $7, 1(%rsi)
    jne     .Lname
    cmpl    $10, %eax
    jb      .Lfail
    movl    4(%rsi), %edx
    cmpl    (%r13), %edx
    jne     .Lname
    movw    8(%rsi), %dx
    cmpw    4(%r13), %dx
    jne     .Lname
    leal    -10(%rax), %ebx
    leaq    line(%rip), %rdi
    movq    %r13, %rsi
    call    format_bdaddr
    movw    $0x2020, line+17(%rip)
    leaq    line+19(%rip), %rdi
    cmpb    $0, packet+3(%rip)
    jne     .Lunknown
    leaq    packet+10(%rip), %rsi
    movl    %ebx, %ecx
    jmp     .Lcopy
.Lunknown:
    leaq    unknown(%rip), %rsi
    movl    $9, %ecx
.Lcopy:
    testl   %ecx, %ecx
    jz      .Lprint
    lodsb
    testb   %al, %al
    jz      .Lprint
    cmpb    $32, %al
    jb      .Lreplace
    cmpb    $127, %al
    jne     .Lstore
.Lreplace:
    movb    $63, %al
.Lstore:
    stosb
    decl    %ecx
    jmp     .Lcopy
.Lprint:
    movb    $10, %al
    stosb
    leaq    line(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    addq    $6, %r13
    decl    %r14d
    jmp     .Lnext
.Ldone:
    .endm
    .include "../controller.inc"

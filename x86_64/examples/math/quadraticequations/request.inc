# =============================================================================
# Project:      asm-linux-maintenance
# File:         request.inc
# Description:  CGI environment lookup, exact-length POST reads and form fields.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_brk, 12
    .equ    body_limit, 4096

    .section .bss
    .balign 8
fields:
d:
    .skip   8
x1:
    .skip   8
x2:
    .skip   8

    .section .text

# Function:     read_form
# Input:        r12 = envp, called once by _start.
# Output:       d, x1, x2 signed quadwords. Non-POST exits silently.
# Clobbers:     caller-saved registers, flags. Fatal errors exit directly.
    .type   read_form, @function
read_form:
    pushq   %rbx
    movq    %r12, %rdi
    movl    $body_limit, %esi
    movl    $1, %edx
    call    cgi_read_post
    cmpl    $1, %eax
    je      .Lok
    testl   %eax, %eax
    jnz     .Lbad
    testq   %rdx, %rdx
    jz      .Lbad
    movq    %rsi, %r8
    leaq    (%rsi,%rdx), %r9
    movl    $38, (%r9)                  # Append '&' and three zero bytes
    movq    %r8, %rsi
    xorl    %ebx, %ebx                  # Seen-field bit mask
.Lkey:
    xorl    %ecx, %ecx
    cmpw    $0x3d64, (%rsi)             # d=
    je      .Lkey_end
    movl    (%rsi), %eax
    andl    $0xffffff, %eax
    incq    %rsi
    incl    %ecx
    cmpl    $0x3d3178, %eax             # x1=
    je      .Lkey_end
    incl    %ecx
    cmpl    $0x3d3278, %eax             # x2=
    jne     .Lbad
.Lkey_end:
    btsl    %ecx, %ebx
    jc      .Lbad
    addq    $2, %rsi
    xorl    %r10d, %r10d
    cmpb    $'-', (%rsi)
    jne     .Lpositive
    incl    %r10d
    incq    %rsi
    jmp     .Ldigits
.Lpositive:
    movl    (%rsi), %eax
    andl    $0xdfffff, %eax
    cmpl    $0x423225, %eax             # %2B or %2b
    jne     .Ldigits
    addq    $3, %rsi
.Ldigits:
    xorl    %edx, %edx
.Ldigit:
    # Accumulate negatively so INT64_MIN has a representable magnitude.
    lodsb
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Lbad
    movzbl  %al, %eax
    imulq   $10, %rdx, %rdx
    jo      .Lbad
    subq    %rax, %rdx
    jo      .Lbad
    cmpb    $'&', (%rsi)
    jne     .Ldigit
    testl   %r10d, %r10d
    jnz     .Lstore
    negq    %rdx
    jo      .Lbad
.Lstore:
    leaq    fields(%rip), %rdi
    movq    %rdx, (%rdi,%rcx,8)
    incq    %rsi
    cmpq    %r9, %rsi
    jb      .Lkey
    je      .Lbad                       # Trailing '&' means an empty field
    cmpl    $7, %ebx
    jne     .Lbad
    movq    %r8, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %rdi, %rax
    jne     .Lbad
    popq    %rbx
    ret
    .size   read_form, .-read_form

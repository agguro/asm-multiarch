# =============================================================================
# Project:      asm-linux-maintenance
# File:         ipv4.s
# Description:  Convert dotted IPv4 text to a dword and reverse byte order.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     ipv4_parse / IP2Hex
# Input:        NUL-terminated ASCII in rdi (SysV) or rsi (original IP2Hex).
# Output:       rax = zero-extended address, first octet most significant.
#               Return -1 on malformed input. Leading zeros are decimal.
# Clobbers:     rcx, rdx, rsi, rdi, r8-r11, flags.
    .global ipv4_parse
    .type   ipv4_parse, @function
ipv4_parse:
    movq    %rdi, %rsi
    .global IP2Hex
    .type   IP2Hex, @function
IP2Hex:
    cld
    movq    %rsi, %rdi
    movl    $16, %ecx                   # At most 15 characters plus NUL
    xorl    %eax, %eax
    repne scasb
    jne     .Lerror
    cmpl    $8, %ecx
    ja      .Lerror                     # Fewer than seven characters
    leaq    -1(%rdi), %r9               # Do not replace the terminator
    movq    %rsi, %rdi
    movl    $4, %r8d
    xorl    %r10d, %r10d
.Lgroup:
    movq    %r9, %rcx
    subq    %rdi, %rcx
    jbe     .Lerror
    movb    $'.', %al
    cmpl    $1, %r8d
    je      .Llast
    repne scasb
    jne     .Lerror
    jmp     .Lsize
.Llast:
    leaq    1(%r9), %rdi                # Final group ends at NUL
.Lsize:
    leaq    -1(%rdi), %rcx
    subq    %rsi, %rcx
    jz      .Lerror
    cmpq    $3, %rcx
    ja      .Lerror
    xorl    %edx, %edx
.Ldigit:
    lodsb
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Lerror
    movzbl  %al, %eax
    movl    %edx, %r11d
    shll    $3, %r11d                   # Multiply by ten as 8n + 2n
    shll    $1, %edx
    addl    %r11d, %edx
    addl    %eax, %edx
    loop    .Ldigit
    cmpl    $255, %edx
    ja      .Lerror
    shll    $8, %r10d
    orl     %edx, %r10d
    movq    %rdi, %rsi
    decl    %r8d
    jnz     .Lgroup
    movl    %r10d, %eax
    ret
.Lerror:
    movq    $-1, %rax
    ret
    .size   IP2Hex, .-IP2Hex
    .size   ipv4_parse, .-ipv4_parse

# Function:     ipv4_reverse / htond / ntohd
# Input:        edi (SysV) or eax (historical aliases) = dword.
# Output:       eax = byte-reversed input. The operation is its own inverse.
# Clobbers:     flags.
    .global ipv4_reverse
    .type   ipv4_reverse, @function
ipv4_reverse:
    movl    %edi, %eax
    .global htond, ntohd
    .type   htond, @function
    .type   ntohd, @function
htond:
ntohd:
    rolw    $8, %ax
    roll    $16, %eax
    rolw    $8, %ax
    ret
    .size   htond, .-htond
    .size   ntohd, .-ntohd
    .size   ipv4_reverse, .-ipv4_reverse

    .section .note.GNU-stack,"",@progbits

# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print Gregorian Easter dates by the archive epact method.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .equ    first_year, 1583
    .equ    last_year, 3000

    .section .data
date:
    .ascii  "00/00/0000\n"
    .equ    date_size, .-date

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $first_year, %r12d
    leaq    date(%rip), %r13
.Lyear:
    movl    %r12d, %edi
    call    easter
    movl    %edx, %r8d
    movl    $10, %ecx
    call    pair
    movw    %ax, (%r13)
    movl    %r8d, %eax
    call    pair
    movw    %ax, 3(%r13)
    movl    %r12d, %eax
    xorl    %edx, %edx
    movl    $100, %esi
    divl    %esi
    movl    %edx, %r8d
    call    pair
    movw    %ax, 6(%r13)
    movl    %r8d, %eax
    call    pair
    movw    %ax, 8(%r13)
    movl    $1, %edi
    movq    %r13, %rsi
    movl    $date_size, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    incl    %r12d
    cmpl    $last_year, %r12d
    jbe     .Lyear
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     pair
# Input:        ax = number from 0 to 99, cl = 10.
# Output:       al = tens digit, ah = units digit, both ASCII.
# Clobbers:     ax, flags.
    .type   pair, @function
pair:
    divb    %cl
    addw    $0x3030, %ax
    ret
    .size   pair, .-pair

# Function:     easter
# Input:        edi = Gregorian year A in 1583..3000.
# Output:       eax = day, edx = month.
# Clobbers:     eax, ecx, edx, esi, r8-r11, flags.
    .type   easter, @function
easter:
    movl    %edi, %eax
    xorl    %edx, %edx
    movl    $19, %ecx
    divl    %ecx
    leal    1(%rdx), %r8d               # Golden number G = A mod 19 + 1
    movl    %edi, %eax
    xorl    %edx, %edx
    movl    $100, %ecx
    divl    %ecx
    incl    %eax                        # Century C = floor(A/100) + 1
    leal    (%rax,%rax,2), %r9d
    shrl    $2, %r9d
    subl    $12, %r9d                   # Solar correction X = floor(3C/4) - 12
    leal    5(,%rax,8), %eax
    xorl    %edx, %edx
    movl    $25, %ecx
    divl    %ecx
    subl    $5, %eax                    # Lunar correction Y = floor((8C+5)/25) - 5
    leal    (%rdi,%rdi,4), %r10d
    shrl    $2, %r10d
    subl    $10, %r10d
    subl    %r9d, %r10d                 # Sunday offset Z = floor(5A/4) - 10 - X
    imull   $11, %r8d, %esi
    leal    20(%rax,%rsi), %eax
    subl    %r9d, %eax
    xorl    %edx, %edx
    movl    $30, %ecx
    divl    %ecx                        # Epact E = (11G + 20 + Y - X) mod 30
    cmpl    $24, %edx
    je      .Ladjust
    cmpl    $25, %edx
    jne     .Lmoon
    cmpl    $11, %r8d
    jbe     .Lmoon
.Ladjust:
    incl    %edx
.Lmoon:
    movl    $44, %r11d
    subl    %edx, %r11d
    cmpl    $21, %r11d                  # Full moon on or after March 21
    jae     .Lsunday
    addl    $30, %r11d
.Lsunday:
    leal    (%r10,%r11), %eax
    xorl    %edx, %edx
    movl    $7, %ecx
    divl    %ecx
    leal    7(%r11), %eax
    subl    %edx, %eax                  # Always advance to the following Sunday
    movl    $3, %edx
    cmpl    $31, %eax
    jbe     .Ldone
    subl    $31, %eax
    incl    %edx
.Ldone:
    ret
    .size   easter, .-easter

    .section .note.GNU-stack,"",@progbits

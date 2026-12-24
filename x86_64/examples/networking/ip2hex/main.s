# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show both dword byte orders for a dotted IPv4 address.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .rodata
usage:
    .ascii  "usage: ip2hex ipaddress\nwhere ipaddress is xxx.xxx.xxx.xxx\n"
    .equ    usage_size, .-usage

    .section .bss
lines:
    .skip   18

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lusage
    movq    16(%rsp), %rsi
    call    IP2Hex
    testq   %rax, %rax                  # 0xffffffff is valid, -1 is not
    js      .Lusage
    leaq    lines(%rip), %rdi
    call    hex_line
    call    htond
    call    hex_line
    leaq    lines(%rip), %rsi
    movl    $18, %edx
    jmp     .Lwrite
.Lusage:
    leaq    usage(%rip), %rsi
    movl    $usage_size, %edx
.Lwrite:
    movl    $1, %edi
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     hex_line
# Input:        eax = dword, rdi = space for nine bytes.
# Output:       rdi advanced past eight uppercase digits and LF. Preserve eax.
# Clobbers:     rcx, rdx, flags.
    .type   hex_line, @function
hex_line:
    movl    %eax, %edx
    movl    $8, %ecx
.Lnibble:
    roll    $4, %edx                    # Next high nibble wraps into low bits
    movb    %dl, %al
    andb    $15, %al
    orb     $'0', %al
    cmpb    $'9', %al
    jbe     .Lstore
    addb    $7, %al
.Lstore:
    stosb
    loop    .Lnibble
    movb    $10, %al
    stosb
    movl    %edx, %eax                  # Eight rotates restore the input
    ret
    .size   hex_line, .-hex_line

    .section .note.GNU-stack,"",@progbits

# =============================================================================
# Project:      asm-linux-maintenance
# File:         dump.inc
# Description:  Show a bounded CGI POST body as character and hexadecimal rows.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_brk, 12
    .equ    SYS_exit, 60

    .section .rodata
top:
    .ascii  "Content-type: text/html\n\n<!DOCTYPE html><html><head>"
    .ascii  "<title>Show RAW POST DATA</title></head><body>"
    .ascii  "<pre><div id=\"chars\" style=\"float:left;margin-right:100px;\">"
    .equ    top_len, .-top
middle:
    .ascii  "</div><div id=\"hex\" style=\"float:left; border-left: 1px solid #ccc;padding-left: 10px;\">"
    .equ    middle_len, .-middle
bottom:
    .ascii  "</div></pre></body></html>"
    .equ    bottom_len, .-bottom
    .section .bss
response:
    .skip   top_len+middle_len+bottom_len+9*max_body+12*(max_body/columns)

    .macro  append label
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %ecx
    rep movsb
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %rdi
    movl    $max_body, %esi
    movl    $1, %edx
    call    cgi_read_post
    cmpl    $1, %eax
    je      .Lok
    cmpl    $2, %eax
    je      .Llimited
    testl   %eax, %eax
    jnz     .Lbad
    movq    %rsi, %r12
    movq    %rdx, %r13
    leaq    response(%rip), %rdi
    append  top
    xorl    %r10d, %r10d
    call    ConvertBuffer
    append  middle
    movl    $1, %r10d
    call    ConvertBuffer
    append  bottom
    leaq    response(%rip), %rsi
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movq    %r12, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r12, %rax
    jne     .Lbad
    jmp     .Lwrite
.Llimited:
    leaq    limited(%rip), %rsi
    movl    $limited_len, %edx
.Lwrite:
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     ConvertBuffer
# Input:        r12 = body, r13 = length, r10d = 0 for characters or 1 for hex.
#               rdi = response cursor with room for a complete column.
# Output:       Advance rdi past the column. Each full row ends in a break.
# Clobbers:     rax, rcx, rdx, rsi, r8, flags.
    .type   ConvertBuffer, @function
ConvertBuffer:
    movq    %r12, %rsi
    movq    %r13, %rcx
    testq   %rcx, %rcx
    jz      .Ldone
    movl    $columns, %r8d
.Lbyte:
    movzbl  (%rsi), %eax
    incq    %rsi
    testl   %r10d, %r10d
    jnz     .Lhex
    cmpb    $32, %al
    jb      .Ldot
    cmpb    $126, %al
    jbe     .Lentity
.Ldot:
    movb    $'.', %al
.Lentity:
    movw    $0x2326, (%rdi)             # Numeric character reference prefix
    movb    $'x', 2(%rdi)
    addq    $3, %rdi
    jmp     .Ldigits
.Lhex:
    movb    $' ', (%rdi)
    incq    %rdi
.Ldigits:
    .ifdef  separate_nibbles
    movb    %al, %dl                    # Project version masks DL and shifts DH
    andb    $15, %dl
    cmpb    $9, %dl
    jbe     .Llow_digit
    addb    $7, %dl
.Llow_digit:
    addb    $'0', %dl
    movb    %al, %dh
    shrb    $4, %dh
    cmpb    $9, %dh
    jbe     .Lhigh_digit
    addb    $7, %dh
.Lhigh_digit:
    addb    $'0', %dh
    movb    %dh, %al
    movb    %dl, %ah
    .else
    shlw    $4, %ax                     # Split the two nibbles into AH and AL
    shrb    $4, %al
    orw     $0x3030, %ax
    cmpb    $'9', %al
    jbe     .Lhigh
    addb    $7, %al
.Lhigh:
    cmpb    $'9', %ah
    jbe     .Lstore
    addb    $7, %ah
.Lstore:
    rolw    $8, %ax
    .endif
    stosw
    testl   %r10d, %r10d
    jnz     .Lrow
    movb    $59, (%rdi)                 # Terminate the HTML entity
    incq    %rdi
.Lrow:
    decl    %r8d
    jnz     .Lmore
    movl    $0x2072623c, (%rdi)         # <br />
    movw    $0x3e2f, 4(%rdi)
    addq    $6, %rdi
    movl    $columns, %r8d
.Lmore:
    decq    %rcx
    jnz     .Lbyte
.Ldone:
    ret
    .size   ConvertBuffer, .-ConvertBuffer

    .section .note.GNU-stack,"",@progbits

# =============================================================================
# Project:      asm-linux-maintenance
# File:         table.inc
# Description:  Render encoded GET and POST fields in the archive's HTML table.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
table_start:
    .ascii  "<table align=\"left\" width=\"25%\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" class=\"params\">"
    .ascii  "<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class=\"name\">"
    .equ    table_start_len, .-table_start
column:
    .ascii  "</td><td class=\"value\">"
    .equ    column_len, .-column
row:
    .ascii  "</td></tr><tr><td class=\"name\">"
    .equ    row_len, .-row
table_end:
    .ascii  "</td></tr></table>"
    .equ    table_end_len, .-table_end
bottom:
    .ascii  "</pre></body></html>"
    .equ    bottom_len, .-bottom
less:
    .ascii  "&lt;"
    .equ    less_len, .-less
greater:
    .ascii  "&gt;"
    .equ    greater_len, .-greater
amp:
    .ascii  "&amp;"
    .equ    amp_len, .-amp

    .macro  output
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endm

    .macro  emit label
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    output
    .endm

    .section .text

# Function:     render
# Input:        rsi = form bytes, rdx = length, edi = 0 for text or 1 for cells.
# Output:       Write escaped HTML to stdout. Exit via .Lbad on write failure.
# Clobbers:     SysV caller-saved registers and flags.
    .type   render, @function
render:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movl    %edi, %ebx
    movq    %rsi, %r12
    leaq    (%rsi,%rdx), %r13
.Lscan:
    cmpq    %r13, %r12
    je      .Ldone
    movzbl  (%r12), %eax
    incq    %r12
    cmpb    $'<', %al
    je      .Lless
    cmpb    $'>', %al
    je      .Lgreater
    cmpb    $'&', %al
    je      .Lamp
    cmpb    $'=', %al
    jne     .Lcopy
    cmpl    $1, %ebx                    # Only the first '=' opens a value
    jne     .Lcopy
    movl    $2, %ebx
    emit    column
    jmp     .Lscan
.Lamp:
    testl   %ebx, %ebx
    jz      .Ltext_amp
    movl    $1, %ebx
    emit    row
    jmp     .Lscan
.Ltext_amp:
    emit    amp
    jmp     .Lscan
.Lless:
    emit    less
    jmp     .Lscan
.Lgreater:
    emit    greater
    jmp     .Lscan
.Lcopy:
    leaq    -1(%r12), %rsi
    movl    $1, %edx
    output
    jmp     .Lscan
.Ldone:
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   render, .-render

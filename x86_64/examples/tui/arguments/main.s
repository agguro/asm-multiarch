# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Adolfo Aguas Guerreiro (agguro), original subtree
# Description:  Inspect argc and argv with both historical count conventions.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .equ    SYS_exit, 60
    .equ    DIGITS, 20
    .section .rodata
.Lcount:
    .asciz  "argc        : "
.Lprogram:
    .asciz  "\nProgramname : "
.Largs:
    .asciz  "\nargv[]      : "
.Lspace:
    .asciz  " "
.Lnewline:
    .asciz  "\n"

    .section .bss
.Ldigits:
    .skip   DIGITS+1                    # Reserve an explicit trailing zero

    .section .text

# Print one terminated span using the selected historical strategy.
    .macro emit
    movl    $STDOUT, %edi
    .if     ARCHIVE
    call    write_string_bytes
    .else
    call    print_stringz
    .endif
    testq   %rax, %rax
    js      .Lerror
    .endm

# Function:     _start
# Input:        Linux process stack: argc, argv pointers, NULL, then envp.
# Output:       Labels and arguments on stdout; exit zero or one on error.
# Clobbers:     Process entry, no caller. Keep the aligned initial rsp intact.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movq    (%rsp), %r12
    leaq    8(%rsp), %r13               # Walk via a cursor, never pop across calls
    leaq    .Lcount(%rip), %rsi
    emit
    movq    %r12, %rdi
    .if     ARCHIVE
    testq   %rdi, %rdi
    jz      .Lnumber
    decq    %rdi                        # NASM counted only user arguments
.Lnumber:
    call    divide_count
    emit
    .else
    leaq    .Ldigits(%rip), %rsi
    movl    $DIGITS, %edx
    call    u64toa
    testq   %rax, %rax
    jnz     .Lerror
    movl    $STDOUT, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    .endif

    leaq    .Lprogram(%rip), %rsi
    emit
    testq   %r12, %r12
    jz      .Llabel
    movq    (%r13), %rsi
    emit
    addq    $8, %r13
.Llabel:
    leaq    .Largs(%rip), %rsi
    emit
.Lnext:
    movq    (%r13), %rsi
    testq   %rsi, %rsi                  # NULL sentinel, not an empty string
    jz      .Lfinish
    emit
    addq    $8, %r13
    .if     ARCHIVE
    cmpq    $0, (%r13)                  # No trailing space in this variant
    je      .Lfinish
    .endif
    leaq    .Lspace(%rip), %rsi
    emit
    jmp     .Lnext
.Lfinish:
    leaq    .Lnewline(%rip), %rsi
    emit
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .if     ARCHIVE
# Function:     divide_count (private)
# Input:        rdi = unsigned count.
# Output:       rsi = first digit in the local NUL-terminated buffer.
# Clobbers:     rax, rcx, rdx, flags. Leaf; non-reentrant demo storage.
    .type   divide_count, @function
divide_count:
    .cfi_startproc
    leaq    .Ldigits+DIGITS(%rip), %rsi
    movq    %rdi, %rax
    movl    $10, %ecx
.Ldigit:
    xorl    %edx, %edx
    divq    %rcx
    addb    $'0', %dl
    decq    %rsi
    movb    %dl, (%rsi)
    testq   %rax, %rax
    jnz     .Ldigit
    ret
    .cfi_endproc
    .size   divide_count, .-divide_count

    .endif

    .section .note.GNU-stack,"",@progbits

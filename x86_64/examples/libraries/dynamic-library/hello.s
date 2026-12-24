# =============================================================================
# Project:      asm-linux-maintenance
# File:         hello.s
# Source:       x86_64/examples/tui/basics/dynamic-library/hello.asm
# Description:  Compare direct access, value access and pointer indirection.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lfirst:
    .ascii  "hello from mainprogram!\n"
    .equ    FIRST_SIZE, .-.Lfirst
.Lagain:
    .ascii  "hello again from mainprogram!\n"
    .equ    AGAIN_SIZE, .-.Lagain
.Lend:
    .ascii  "end program\n"
    .equ    END_SIZE, .-.Lend
    .section .data
    .balign 8
.Laddress:
    .quad   .Lend
.Llength:
    .quad   END_SIZE

    .section .text

# Function:     _start
# Input:        None.
# Output:       Exit 0 after eight lines or 1 on write failure.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    leaq    .Lfirst(%rip), %rsi
    movl    $FIRST_SIZE, %edx
    call    WriteExternalString@PLT
    testq   %rax, %rax
    js      .Lfailed

    # Read the exported bytes and length directly through the GOT.
    movq    hellostring@GOTPCREL(%rip), %rsi
    movq    hellostring.length@GOTPCREL(%rip), %rax
    movq    (%rax), %rdx
    call    WriteExternalString@PLT
    testq   %rax, %rax
    js      .Lfailed
    call    GetString@PLT
    movl    $1, %edi                    # stdout
    movl    $1, %eax                    # Linux write
    syscall
    testq   %rax, %rax
    js      .Lfailed
    call    WriteInternalString@PLT
    testq   %rax, %rax
    js      .Lfailed

    # Change the exported slots, then change them through the setter.
    leaq    .Lagain(%rip), %rax
    movq    hellostring.pointer@GOTPCREL(%rip), %rcx
    movq    %rax, (%rcx)
    movq    hellostring.length@GOTPCREL(%rip), %rcx
    movq    $AGAIN_SIZE, (%rcx)
    call    WriteInternalString@PLT
    testq   %rax, %rax
    js      .Lfailed
    leaq    .Lfirst(%rip), %rsi
    movl    $FIRST_SIZE, %edx
    call    SetString@PLT
    call    WriteInternalString@PLT
    testq   %rax, %rax
    js      .Lfailed

    # GetStringPointer returns two addresses. Dereference each once.
    call    GetStringPointer@PLT
    movq    (%rsi), %rsi
    movq    (%rdx), %rdx
    call    WriteExternalString@PLT
    testq   %rax, %rax
    js      .Lfailed
    leaq    .Laddress(%rip), %rsi
    leaq    .Llength(%rip), %rdx
    call    SetStringPointer@PLT
    call    WriteInternalString@PLT
    testq   %rax, %rax
    js      .Lfailed
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailed:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits

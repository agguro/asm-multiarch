# =============================================================================
# Project:      asm-linux-maintenance
# File:         libhello.s
# Source:       x86_64/examples/tui/basics/dynamic-library/libhello.asm
# Description:  Return string values or addresses of the slots holding them.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_write, 1
    .equ    STDOUT_FILENO, 1
    .section .data
    .global hellostring
    .type   hellostring, @object
hellostring:
    .ascii  "hello from the library...\n"
    .equ    LENGTH, .-hellostring
    .size   hellostring, LENGTH
    .balign 8
    .global hellostring.length
    .type   hellostring.length, @object
hellostring.length:
    .quad   LENGTH
    .size   hellostring.length, 8
    .global hellostring.pointer
    .type   hellostring.pointer, @object
hellostring.pointer:
    .quad   hellostring
    .size   hellostring.pointer, 8

    .if REDIRECT
    # Keep mutable slot addresses in ordinary data. The loader's GOT
    # remains protected after relocation, even when the caller redirects.
.Lpointer_slot:
    .quad   hellostring.pointer
.Llength_slot:
    .quad   hellostring.length
    .endif

    .section .text

# Function:     GetStringPointer
# Input:        None.
# Output:       rsi = address of pointer slot, rdx = address of length slot.
# Clobbers:     rsi, rdx.
    .global GetStringPointer
    .type   GetStringPointer, @function
GetStringPointer:
    .if REDIRECT
    movq    .Lpointer_slot(%rip), %rsi
    movq    .Llength_slot(%rip), %rdx
    .else
    leaq    hellostring.pointer(%rip), %rsi
    leaq    hellostring.length(%rip), %rdx
    .endif
    ret
    .size   GetStringPointer, .-GetStringPointer

# Function:     GetString
# Input:        None.
# Output:       rsi = borrowed byte pointer, rdx = byte count.
# Clobbers:     rsi, rdx and flags.
    .global GetString
    .type   GetString, @function
GetString:
    subq    $8, %rsp
    call    GetStringPointer
    addq    $8, %rsp
    movq    (%rsi), %rsi
    movq    (%rdx), %rdx
    ret
    .size   GetString, .-GetString

# Function:     SetString
# Input:        rsi = readable bytes, rdx = count.
# Output:       Store both values through the current writable slots.
# Clobbers:     rax, rcx, rsi, rdx and flags.
    .global SetString
    .type   SetString, @function
SetString:
    movq    %rsi, %rax
    movq    %rdx, %rcx
    subq    $8, %rsp
    call    GetStringPointer             # Local binding preserves rax and rcx
    addq    $8, %rsp
    movq    %rax, (%rsi)
    movq    %rcx, (%rdx)
    ret
    .size   SetString, .-SetString

# Function:     SetStringPointer
# Input:        rsi = address of pointer slot, rdx = address of length slot.
# Output:       Redirect to these slots or copy their current values.
# Clobbers:     rax, rcx, rsi, rdx and flags.
    .global SetStringPointer
    .type   SetStringPointer, @function
SetStringPointer:
    .if REDIRECT
    movq    %rsi, .Lpointer_slot(%rip)
    movq    %rdx, .Llength_slot(%rip)
    ret
    .else
    movq    (%rsi), %rsi
    movq    (%rdx), %rdx
    jmp     SetString
    .endif
    .size   SetStringPointer, .-SetStringPointer

# Function:     WriteInternalString
# Input:        None.
# Output:       rax = raw stdout write result for the current byte span.
# Clobbers:     rax, rdi, rsi, rdx, rcx, r11 and flags.
    .global WriteInternalString
    .type   WriteInternalString, @function
WriteInternalString:
    subq    $8, %rsp
    call    GetString
    addq    $8, %rsp
    jmp     WriteExternalString
    .size   WriteInternalString, .-WriteInternalString

# Function:     WriteExternalString
# Input:        rsi = readable bytes, rdx = count.
# Output:       rax = byte count or negative errno from one write.
# Clobbers:     rax, rdi, rcx, r11 and flags.
    .global WriteExternalString
    .type   WriteExternalString, @function
WriteExternalString:
    movl    $STDOUT_FILENO, %edi
    movl    $SYS_write, %eax
    syscall
    ret
    .size   WriteExternalString, .-WriteExternalString

    .section .note.GNU-stack,"",@progbits

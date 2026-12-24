# Source: nasm-archive/projects/OOP/Bits/bits.asm
# description: this is my first attempt to program in OOP style. Most if not all of the
.intel_syntax noprefix
.code64
.set __field, 0
.equ BIT_STRUC, __field
.equ BIT_STRUC.value, __field
.set __field, __field + 1*(1)
.equ BIT_STRUC.Set, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.Reset, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.Invert, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.Get, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.Load, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.OnChanged, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.OnSet, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC.OnReset, __field
.set __field, __field + 8*(1)
.equ BIT_STRUC_size, (__field-BIT_STRUC)

.section .text
__base.text:

.section .text
BITLoad:
    mov rcx, rax
    sub rcx, OFFSET FLAT:BIT_STRUC.Load - BIT_STRUC.value
    jmp __macro_setvalue
BITReset:
    mov rcx, rax
    sub rcx, OFFSET FLAT:BIT_STRUC.Reset - BIT_STRUC.value
    mov dl, 0
    jmp __macro_setvalue
BITSet:
    mov rcx, rax
    sub rcx, OFFSET FLAT:BIT_STRUC.Set - BIT_STRUC.value
    mov dl, 1
    jmp __macro_setvalue
BITGet:
    mov rcx, rax
    sub rcx, OFFSET FLAT:BIT_STRUC.Get - BIT_STRUC.value
    mov dl, BYTE ptr [rcx]
    ret
BITInvert:
    mov rcx, rax
    sub rcx, OFFSET FLAT:BIT_STRUC.Invert - BIT_STRUC.value
    mov dl, BYTE ptr [rcx]
    xor dl, 1
    jmp __macro_savevalue
__macro_setvalue:
    cmp BYTE ptr [rcx], dl
    je __macro_checkvalue
__macro_savevalue:
    mov BYTE ptr [rcx], dl
    push rcx
    add rcx, OFFSET FLAT:BIT_STRUC.OnChanged
    call __macro_execute
    pop rcx
__macro_checkvalue:
    cmp BYTE ptr [rcx], 0
    je __macro_OnReset
    add rcx, OFFSET FLAT:BIT_STRUC.OnSet
    jmp __macro_execute
__macro_OnReset:
    add rcx, OFFSET FLAT:BIT_STRUC.OnReset
__macro_execute:
    mov rax, [rcx]
    cmp rax, 0
    je __macro_done
    push rax
    push rcx
    push rdx
    call rax
    pop rdx
    pop rcx
    pop rax
__macro_done:
    ret

.section .bss
__base.bss:

.section .data
__base.data:

.section .data
a:
__macro9_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro9_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro9_strucstart))
    .zero (BIT_STRUC_size-(.-__macro9_strucstart))
.endif

.section .data
b:
__macro22_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro22_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro22_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro22_strucstart))
    .zero (BIT_STRUC_size-(.-__macro22_strucstart))
.endif
changed:
    .ascii "has changed - "
.equ changed.length, .-changed
set:
    .ascii "is set"
    .byte 10
.equ set.length, .-set
reset:
    .ascii "is reset"
    .byte 10
.equ reset.length, .-reset
bita:
    .ascii "bit a "
.equ bita.length, .-bita
bitb:
    .ascii "bit b "
.equ bitb.length, .-bitb

.section .text
.global _start
_start:
    mov rdx, OFFSET FLAT:OnAChanged
    mov rax, OFFSET FLAT:a+BIT_STRUC.OnChanged
    mov [rax], rdx
    mov rdx, OFFSET FLAT:OnASet
    mov rax, OFFSET FLAT:a+BIT_STRUC.OnSet
    mov [rax], rdx
    mov rdx, OFFSET FLAT:OnAReset
    mov rax, OFFSET FLAT:a+BIT_STRUC.OnReset
    mov [rax], rdx
    mov rdx, OFFSET FLAT:OnBChanged
    mov rax, OFFSET FLAT:b+BIT_STRUC.OnChanged
    mov [rax], rdx
    mov rdx, OFFSET FLAT:OnBSet
    mov rax, OFFSET FLAT:b+BIT_STRUC.OnSet
    mov [rax], rdx
    mov rdx, OFFSET FLAT:OnBReset
    mov rax, OFFSET FLAT:b+BIT_STRUC.OnReset
    mov [rax], rdx
    mov rax, OFFSET FLAT:a+BIT_STRUC.Set
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:a+BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:a+BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:a+BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:a+BIT_STRUC.Get
    call QWORD ptr [rax]
    mov dl, 1
    mov rax, OFFSET FLAT:a+BIT_STRUC.Load
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:b+BIT_STRUC.Set
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:b+BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:b+BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:b+BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:b+BIT_STRUC.Get
    call QWORD ptr [rax]
    mov dl, 0
    mov rax, OFFSET FLAT:b+BIT_STRUC.Load
    call QWORD ptr [rax]
    xor rdi, rdi
    mov eax, 60
    syscall
OnAChanged:
    mov rdx, OFFSET FLAT:bita.length
    mov rsi, OFFSET FLAT:bita
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitChanged
OnASet:
    mov rdx, OFFSET FLAT:bita.length
    mov rsi, OFFSET FLAT:bita
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitSet
OnAReset:
    mov rdx, OFFSET FLAT:bita.length
    mov rsi, OFFSET FLAT:bita
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitReset
OnBChanged:
    mov rdx, OFFSET FLAT:bitb.length
    mov rsi, OFFSET FLAT:bitb
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitChanged
OnBSet:
    mov rdx, OFFSET FLAT:bitb.length
    mov rsi, OFFSET FLAT:bitb
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitSet
OnBReset:
    mov rdx, OFFSET FLAT:bitb.length
    mov rsi, OFFSET FLAT:bitb
    mov edi, 1
    mov eax, 1
    syscall
    jmp OnBitReset
OnBitChanged:
    mov rdx, OFFSET FLAT:changed.length
    mov rsi, OFFSET FLAT:changed
    mov edi, 1
    mov eax, 1
    syscall
    ret
OnBitSet:
    mov rdx, OFFSET FLAT:set.length
    mov rsi, OFFSET FLAT:set
    mov edi, 1
    mov eax, 1
    syscall
    ret
OnBitReset:
    mov rdx, OFFSET FLAT:reset.length
    mov rsi, OFFSET FLAT:reset
    mov edi, 1
    mov eax, 1
    syscall
    ret

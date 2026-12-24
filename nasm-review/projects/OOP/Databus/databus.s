# Source: nasm-archive/projects/OOP/Databus/databus.asm
# description: An other example on OOP, however not with inheritance.
.intel_syntax noprefix
.code64
.set __field, 0
.equ TERMIOS_STRUC, __field
.equ TERMIOS_STRUC.c_iflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_oflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_cflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_lflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_line, __field
.set __field, __field + 1*(1)
.equ TERMIOS_STRUC.c_cc, __field
.set __field, __field + 1*(19)
.equ TERMIOS_STRUC_size, (__field-TERMIOS_STRUC)

.section .text
__base.text:
.set __field, 0
.equ WINSIZE_STRUC, __field
.equ WINSIZE_STRUC.rows, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.cols, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.xpixels, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.ypixels, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC_size, (__field-WINSIZE_STRUC)

.section .text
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
.set __field, 0
.equ DATABUS_STRUC, __field
.equ DATABUS_STRUC.0, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.1, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.2, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.3, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.4, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.5, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.6, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC.7, __field
.set __field, __field + 8*(1)
.equ DATABUS_STRUC_size, (__field-DATABUS_STRUC)

.section .text

.section .bss
__base.bss:

.section .data
__base.data:

.section .data
a:
__macro18_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro18_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro18_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro18_strucstart))
    .zero (BIT_STRUC_size-(.-__macro18_strucstart))
.endif

.section .data
databus:
__macro31_strucstart:
.if ((DATABUS_STRUC.0-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.0-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.0
.if ((DATABUS_STRUC.1-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.1-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.1
.if ((DATABUS_STRUC.2-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.2-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.2
.if ((DATABUS_STRUC.3-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.3-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.3
.if ((DATABUS_STRUC.4-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.4-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.4
.if ((DATABUS_STRUC.5-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.5-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.5
.if ((DATABUS_STRUC.6-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.6-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.6
.if ((DATABUS_STRUC.7-DATABUS_STRUC)-(.-__macro31_strucstart))
    .zero ((DATABUS_STRUC.7-DATABUS_STRUC)-(.-__macro31_strucstart))
.endif
    .quad databus.7
.if (DATABUS_STRUC_size-(.-__macro31_strucstart))
    .zero (DATABUS_STRUC_size-(.-__macro31_strucstart))
.endif

.section .data
databus.0:
__macro43_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro43_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro43_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro43_strucstart))
    .zero (BIT_STRUC_size-(.-__macro43_strucstart))
.endif

.section .data
databus.1:
__macro56_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro56_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro56_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro56_strucstart))
    .zero (BIT_STRUC_size-(.-__macro56_strucstart))
.endif

.section .data
databus.2:
__macro69_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro69_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro69_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro69_strucstart))
    .zero (BIT_STRUC_size-(.-__macro69_strucstart))
.endif

.section .data
databus.3:
__macro82_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro82_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro82_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro82_strucstart))
    .zero (BIT_STRUC_size-(.-__macro82_strucstart))
.endif

.section .data
databus.4:
__macro95_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro95_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro95_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro95_strucstart))
    .zero (BIT_STRUC_size-(.-__macro95_strucstart))
.endif

.section .data
databus.5:
__macro108_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro108_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro108_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro108_strucstart))
    .zero (BIT_STRUC_size-(.-__macro108_strucstart))
.endif

.section .data
databus.6:
__macro121_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro121_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro121_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro121_strucstart))
    .zero (BIT_STRUC_size-(.-__macro121_strucstart))
.endif

.section .data
databus.7:
__macro134_strucstart:
.if ((BIT_STRUC.value-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.value-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .byte 0
.if ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.Set-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad BITSet
.if ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.Reset-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad BITReset
.if ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.Invert-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad BITInvert
.if ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.Get-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad BITGet
.if ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.Load-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad BITLoad
.if ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.OnChanged-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.OnSet-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad 0
.if ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro134_strucstart))
    .zero ((BIT_STRUC.OnReset-BIT_STRUC)-(.-__macro134_strucstart))
.endif
    .quad 0
.if (BIT_STRUC_size-(.-__macro134_strucstart))
    .zero (BIT_STRUC_size-(.-__macro134_strucstart))
.endif
bitchanged:
    .ascii "bit has changed"
    .byte 10
.equ bitchanged.length, .-bitchanged
databuschanged:
    .ascii "databus has changed"
    .byte 10
.equ databuschanged.length, .-databuschanged

.section .text
.global _start
_start:
    mov rdx, OFFSET FLAT:OnBitChanged
    mov rax, OFFSET FLAT:a+BIT_STRUC.OnChanged
    mov [rax], rdx
    mov rax, OFFSET FLAT:a+BIT_STRUC.Set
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
    mov rdx, OFFSET FLAT:OnDatabusChanged
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.0
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.OnChanged
    mov [rax], rdx
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.0
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.0
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.0
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.0
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.1
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.1
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.1
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.1
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.2
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.2
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.2
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.2
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.3
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.3
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.3
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.3
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.4
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.4
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.4
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.4
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.5
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.5
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.5
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.5
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.6
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.6
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.6
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.6
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.7
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Set
    call [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.7
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Reset
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.7
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Invert
    call QWORD ptr [rax]
    mov rax, OFFSET FLAT:databus+DATABUS_STRUC.7
    mov rax, [rax]
    add rax, OFFSET FLAT:BIT_STRUC.Get
    call QWORD ptr [rax]
    xor rdi, rdi
    mov eax, 60
    syscall
OnBitChanged:
    mov rdx, OFFSET FLAT:bitchanged.length
    mov rsi, OFFSET FLAT:bitchanged
    mov edi, 1
    mov eax, 1
    syscall
    ret
OnDatabusChanged:
    mov rdx, OFFSET FLAT:databuschanged.length
    mov rsi, OFFSET FLAT:databuschanged
    mov edi, 1
    mov eax, 1
    syscall
    ret

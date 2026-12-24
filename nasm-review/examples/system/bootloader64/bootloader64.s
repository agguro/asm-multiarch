# Source: nasm-archive/examples/system/bootloader64/bootloader64.asm
# Description:  64 Bits Bootloader from snippets of site mentioned in source.
__start:
.intel_syntax noprefix
# org 0x7C00
.code16
main:
    jmp 0x0000:main.flushCS
main.flushCS:
    xor ax, ax
    mov ss, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov sp, OFFSET FLAT:main
    cld
    call CPUCheck
    jc main.NoLongMode
    mov edi, 0x9000
    jmp SwitchToLongMode
.code64
main.Long:
    hlt
    jmp main.Long
.code16
main.NoLongMode:
    mov si, OFFSET FLAT:NoLongMode
    call Print
main.Die:
    hlt
    jmp main.Die
.balign 4
IDT:
IDT.Length:
    .short 0
IDT.Base:
    .long 0
SwitchToLongMode:
    push di
    mov ecx, 0x1000
    xor eax, eax
    cld
    rep stosd
    pop di
    lea eax, [di + 0x1000]
    or eax, (1 << 0) | (1 << 1)
    mov es:[di], eax
    lea eax, [di + 0x2000]
    or eax, (1 << 0) | (1 << 1)
    mov es:[di + 0x1000], eax
    lea eax, [di + 0x3000]
    or eax, (1 << 0) | (1 << 1)
    mov es:[di + 0x2000], eax
    push di
    lea di, [di + 0x3000]
    mov eax, (1 << 0) | (1 << 1)
SwitchToLongMode.LoopPageTable:
    mov es:[di], eax
    add eax, 0x1000
    add di, 8
    cmp eax, 0x200000
    jb SwitchToLongMode.LoopPageTable
    pop di
    mov al, 0xFF
    out 0xA1, al
    out 0x21, al
    nop
    nop
    lidt [IDT]
    mov eax, 0b10100000
    mov cr4, eax
    mov edx, edi
    mov cr3, edx
    mov ecx, 0xC0000080
    rdmsr
    or eax, 0x00000100
    wrmsr
    mov ebx, cr0
    or ebx,0x80000001
    mov cr0, ebx
    lgdt [GDT.Pointer]
    jmp 0x0008:LongMode
GDT:
GDT.Null:
    .quad 0x0000000000000000
GDT.Code:
    .quad 0x0020980000000000
    .quad 0x0000900000000000
.balign 4
    .short 0
GDT.Pointer:
    .short . - GDT - 1
    .long GDT
.code64
LongMode:
    mov ax, 0x0010
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov edi, 0xB8000
    mov rcx, 500
    mov rax, 0x1F201F201F201F20
    rep stosq
    mov edi, 0xb8000
    mov rax, 0x1F6C1F6C1F651F48
    mov rcx, 1
    stosq
    mov rax, 0x1F6F1F571F201F6F
    stosq
    mov rax, 0x1F211F641F6C1F72
    stosq
    jmp main.Long
.code16
NoLongMode:
    .ascii "ERROR: CPU does not support long mode."
    .byte 0
CPUCheck:
    pushfd
    pop eax
    mov ecx, eax
    xor eax, 0x200000
    push eax
    popfd
    pushfd
    pop eax
    xor eax, ecx
    shr eax, 21
    and eax, 1
    push ecx
    popfd
    test eax, eax
    jz CPUCheck.NoCPUID
    mov eax, 0x80000000
    cpuid
    cmp eax, 0x80000001
    jb CPUCheck.NoLongMode
    mov eax, 0x80000001
    cpuid
    test edx, 1 << 29
    jz CPUCheck.NoLongMode
    ret
CPUCheck.NoCPUID:
CPUCheck.NoLongMode:
    stc
    ret
Print:
    pushad
Print.Loop:
    lodsb
    test al, al
    je Print.Done
    mov ah, 0x0E
    int 0x10
    jmp Print.Loop
Print.Done:
    popad
    ret
    .zero (510 - (.-__start))
    .short 0xAA55

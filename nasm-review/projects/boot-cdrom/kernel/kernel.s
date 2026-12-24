# Source: nasm-archive/projects/boot-cdrom/kernel/kernel.asm
.intel_syntax noprefix
.set __field, 0
.equ SPECIFICATION_PACKET_STRUC, __field
.equ SPECIFICATION_PACKET_STRUC.packed_size, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.boot_media_type, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.drive_number, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.controller_index, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.logical_block_address, __field
.set __field, __field + 4*(1)
.equ SPECIFICATION_PACKET_STRUC.device_specification, __field
.set __field, __field + 2*(1)
.equ SPECIFICATION_PACKET_STRUC.buffer_segment, __field
.set __field, __field + 2*(1)
.equ SPECIFICATION_PACKET_STRUC.load_segment, __field
.set __field, __field + 2*(1)
.equ SPECIFICATION_PACKET_STRUC.virtual_sectors, __field
.set __field, __field + 2*(1)
.equ SPECIFICATION_PACKET_STRUC.cylinder_count, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.sector_count, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC.head_count, __field
.set __field, __field + 1*(1)
.equ SPECIFICATION_PACKET_STRUC_size, (__field-SPECIFICATION_PACKET_STRUC)

.section .text
__base.text:
.set __field, 0
.equ DISK_ADDRESS_PACKET_STRUC, __field
.equ DISK_ADDRESS_PACKET_STRUC.size, __field
.set __field, __field + 1*(1)
.equ DISK_ADDRESS_PACKET_STRUC.reserved, __field
.set __field, __field + 1*(1)
.equ DISK_ADDRESS_PACKET_STRUC.sectors_to_read, __field
.set __field, __field + 2*(1)
.equ DISK_ADDRESS_PACKET_STRUC.offset, __field
.set __field, __field + 2*(1)
.equ DISK_ADDRESS_PACKET_STRUC.segment, __field
.set __field, __field + 2*(1)
.equ DISK_ADDRESS_PACKET_STRUC.start_absolute_sector, __field
.set __field, __field + 4*(1)
.equ DISK_ADDRESS_PACKET_STRUC.transfer_buffer_address, __field
.set __field, __field + 4*(1)
.equ DISK_ADDRESS_PACKET_STRUC_size, (__field-DISK_ADDRESS_PACKET_STRUC)

.section .text
.code16
os_main:
    cld
    mov ax, cs
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    cli
    mov ss, ax
    mov sp, 0x0FFFE
    sti
    mov byte ptr [bootdrive], dl
    mov ax, 0x4F02
    mov bx, 0x107
    mov ax,0x4F02
    int 0x10
    mov si, OFFSET FLAT:welcome
    call Print
    mov si, OFFSET FLAT:pem1
    call LoadFile
    jc NotFound
    call Execute
    jmp Continue
NotFound:
    mov si, [fileName]
    call Print
    mov si, OFFSET FLAT:notfound
    call Print
    mov si, OFFSET FLAT:pressAnyKey
    call Print
    xor ah, ah
    int 0x16
Continue:
    mov si, OFFSET FLAT:welcome
    call Print
osloop:
    hlt
    jmp osloop
welcome:
    .ascii "Mini Kernel example by Agguro - Version 1.0.0 Beta"
    .byte 10
    .byte 13
    .byte 0
bootdrive:
    .byte 0
fileName:
    .short 0
pem1:
    .ascii "PEM1.BIN"
    .byte 0
pem2:
    .ascii "PEM2.BIN"
    .byte 0
pem3:
    .ascii "PEM3.BIN"
    .byte 0
directoryEntrySize:
    .byte 0
fileSector:
    .long 0
fileSize:
    .long 0
fileNameLength:
    .byte 0
fileNameEntry:
.rept 255
    .ascii " "
.endr
fileEntryNumber:
    .byte 0
notfound:
    .ascii " not found."
    .byte 10
    .byte 13
    .byte 0
pressAnyKey:
    .ascii "press any key to continue..."
    .byte 10
    .byte 13
    .byte 0
stackpointer:
    .short 0
databyte:
    .ascii "00h"
    .byte 10
    .byte 13
    .byte 0
specificationPacket:
__macro9_strucstart:
.if ((SPECIFICATION_PACKET_STRUC.packed_size-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.packed_size-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0x13
.if ((SPECIFICATION_PACKET_STRUC.boot_media_type-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.boot_media_type-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.drive_number-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.drive_number-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.controller_index-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.controller_index-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.logical_block_address-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.logical_block_address-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((SPECIFICATION_PACKET_STRUC.device_specification-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.device_specification-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.buffer_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.buffer_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.load_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.load_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.virtual_sectors-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.virtual_sectors-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.cylinder_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.cylinder_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.sector_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.sector_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.head_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.head_count-SPECIFICATION_PACKET_STRUC)-(.-__macro9_strucstart))
.endif
    .byte 0
.if (SPECIFICATION_PACKET_STRUC_size-(.-__macro9_strucstart))
    .zero (SPECIFICATION_PACKET_STRUC_size-(.-__macro9_strucstart))
.endif
diskAddressPacket:
__macro25_strucstart:
.if ((DISK_ADDRESS_PACKET_STRUC.size-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.size-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .byte 16
.if ((DISK_ADDRESS_PACKET_STRUC.reserved-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.reserved-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .byte 0
.if ((DISK_ADDRESS_PACKET_STRUC.sectors_to_read-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.sectors_to_read-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .short 1
.if ((DISK_ADDRESS_PACKET_STRUC.offset-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.offset-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .short 0x0000
.if ((DISK_ADDRESS_PACKET_STRUC.segment-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.segment-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .short 0x3000
.if ((DISK_ADDRESS_PACKET_STRUC.start_absolute_sector-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.start_absolute_sector-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .long 16
.if ((DISK_ADDRESS_PACKET_STRUC.transfer_buffer_address-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.transfer_buffer_address-DISK_ADDRESS_PACKET_STRUC)-(.-__macro25_strucstart))
.endif
    .long 0
.if (DISK_ADDRESS_PACKET_STRUC_size-(.-__macro25_strucstart))
    .zero (DISK_ADDRESS_PACKET_STRUC_size-(.-__macro25_strucstart))
.endif
Print:
    pusha
    mov ah, 0x0E
    mov bx, 0x000F
Print.repeat:
    lodsb
    cmp al, 0
    je Print.done
    int 0x10
    jmp Print.repeat
Print.done:
    popa
    ret
LoadFile:
    mov [fileName], si
    pushad
    mov es, word ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.segment]
    mov di, word ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.offset]
    mov dl, byte ptr [bootdrive]
    mov ah, 0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jc NonBootable
    mov eax, dword ptr es:[di+158]
    mov dword ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.start_absolute_sector], eax
    mov ah, 0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jnc SearchFile
NonBootable:
    popad
    stc
    ret
SearchFile:
SearchFile.nextDirEntry:
    mov al, byte ptr es:[di]
    mov byte ptr [directoryEntrySize],al
    mov eax, dword ptr es:[di+2]
    mov dword ptr [fileSector], eax
    mov eax, dword ptr es:[di+10]
    mov dword ptr [fileSize], eax
    mov al, byte ptr es:[di+32]
    dec al
    dec al
    mov byte ptr [fileNameLength], al
    xor bx, bx
    xor cx, cx
    mov si, di
    add si, 33
    mov bx, OFFSET FLAT:fileNameEntry
    mov al, byte ptr [fileNameLength]
SearchFile.LoopFileNameEntry:
    mov al, byte ptr es:[si]
    mov byte ptr ds:[bx], al
    inc bx
    inc cx
    inc si
    xor ax, ax
    mov al, byte ptr [fileNameLength]
    cmp cx, ax
    jne SearchFile.LoopFileNameEntry
    mov byte ptr ds:[bx],0
    mov si, OFFSET FLAT:fileNameEntry
    push di
    mov di, [fileName]
SearchFile.CompareLoop:
    mov al, byte ptr [si]
    mov bl, byte ptr [di]
    cmp al, bl
    jne SearchFile.NotEqual
    and al, al
    jz SearchFile.compareDone
    inc di
    inc si
    jmp SearchFile.CompareLoop
SearchFile.NotEqual:
    stc
    jmp SearchFile.compareEnd
SearchFile.compareDone:
    clc
SearchFile.compareEnd:
    pop di
    jnc SearchFile.nextsector
    xor cx, cx
    mov cl, byte ptr [directoryEntrySize]
    add di, cx
    cmp byte ptr es:[di],0
    je NonBootable
    xor cx, cx
    mov bx, OFFSET FLAT:fileNameEntry
SearchFile.ClearFileNameEntry:
    mov byte ptr ds:[bx],0
    inc bx
    inc cx
    cmp cx, 254
    jb SearchFile.ClearFileNameEntry
    mov byte ptr ds:[bx],0
    jmp SearchFile.nextDirEntry
SearchFile.nextsector:
    mov eax, dword ptr [fileSector]
    mov dword ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.start_absolute_sector], eax
    mov eax, dword ptr [fileSize]
    xor edx, edx
    mov ebx, 2048
    div ebx
    inc eax
    mov [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.sectors_to_read], ax
    mov dl, byte ptr [bootdrive]
    mov ah,0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jc NonBootable
    mov eax,dword ptr [diskAddressPacket]
    popad
    clc
    ret
Execute:
    mov word ptr [stackpointer], sp
    mov ax, 0x3000
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ax, 0x7000
    cli
    push sp
    mov ss, ax
    mov sp, 0xFFFE
    sti
    clc
    cld
    xor ax, ax
    xor bx, bx
    xor cx, cx
    xor dx, dx
    xor si, si
    xor di, di
    xor bp, bp
    call 0x3000:0x0000
    mov ax, cs
    cli
    mov ss, ax
    pop sp
    sti
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov sp, word ptr [stackpointer]
    ret

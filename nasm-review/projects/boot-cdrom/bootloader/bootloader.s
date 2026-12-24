# Source: nasm-archive/projects/boot-cdrom/bootloader/bootloader.asm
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
# org 0x7C00
.code16
.global Start
Start:
    jmp 0x0000:FlushCS
bootdrive:
    .byte 0
pressAnyKey:
    .ascii "Press any key to reboot..."
    .byte 13
    .byte 10
    .byte 0
fileName:
    .ascii "KERNEL.BIN"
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
specificationPacket:
__macro11_strucstart:
.if ((SPECIFICATION_PACKET_STRUC.packed_size-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.packed_size-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0x13
.if ((SPECIFICATION_PACKET_STRUC.boot_media_type-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.boot_media_type-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.drive_number-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.drive_number-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.controller_index-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.controller_index-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.logical_block_address-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.logical_block_address-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .long 0
.if ((SPECIFICATION_PACKET_STRUC.device_specification-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.device_specification-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.buffer_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.buffer_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.load_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.load_segment-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.virtual_sectors-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.virtual_sectors-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .short 0
.if ((SPECIFICATION_PACKET_STRUC.cylinder_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.cylinder_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.sector_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.sector_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((SPECIFICATION_PACKET_STRUC.head_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
    .zero ((SPECIFICATION_PACKET_STRUC.head_count-SPECIFICATION_PACKET_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if (SPECIFICATION_PACKET_STRUC_size-(.-__macro11_strucstart))
    .zero (SPECIFICATION_PACKET_STRUC_size-(.-__macro11_strucstart))
.endif
diskAddressPacket:
__macro27_strucstart:
.if ((DISK_ADDRESS_PACKET_STRUC.size-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.size-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .byte 16
.if ((DISK_ADDRESS_PACKET_STRUC.reserved-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.reserved-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .byte 0
.if ((DISK_ADDRESS_PACKET_STRUC.sectors_to_read-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.sectors_to_read-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .short 1
.if ((DISK_ADDRESS_PACKET_STRUC.offset-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.offset-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .short 0x0000
.if ((DISK_ADDRESS_PACKET_STRUC.segment-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.segment-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .short 0x0070
.if ((DISK_ADDRESS_PACKET_STRUC.start_absolute_sector-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.start_absolute_sector-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .long 16
.if ((DISK_ADDRESS_PACKET_STRUC.transfer_buffer_address-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
    .zero ((DISK_ADDRESS_PACKET_STRUC.transfer_buffer_address-DISK_ADDRESS_PACKET_STRUC)-(.-__macro27_strucstart))
.endif
    .long 0
.if (DISK_ADDRESS_PACKET_STRUC_size-(.-__macro27_strucstart))
    .zero (DISK_ADDRESS_PACKET_STRUC_size-(.-__macro27_strucstart))
.endif
FlushCS:
    cli
    mov ax, cs
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0xFFFF
    sti
    mov byte ptr [bootdrive], dl
    and dl, dl
    jz NonBootable
    mov dl, byte ptr [bootdrive]
    mov ah, 0x41
    mov bx, 0x55AA
    int 0x13
    jc NonBootable
    mov dl, byte ptr [bootdrive]
    mov ax, 0x4B01
    mov si, OFFSET FLAT:specificationPacket
    int 0x13
    and dl, byte ptr [specificationPacket+SPECIFICATION_PACKET_STRUC.drive_number]
    jz NonBootable
    mov dl, byte ptr [bootdrive]
    mov ah, 0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jc NonBootable
    mov es, word ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.segment]
    mov di, word ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.offset]
    mov eax, dword ptr es:[di+158]
    mov dword ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.start_absolute_sector], eax
    mov dl, byte ptr [bootdrive]
    mov ah, 0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jnc SearchBootFile
NonBootable:
    mov si, OFFSET FLAT:pressAnyKey
    cld
NonBootable.nextbyte:
    lodsb
    and al, al
    jnz NonBootable.printbyte
    xor ah, ah
    int 0x16
    int 0x19
NonBootable.printbyte:
    mov ah, 0x0E
    mov bx, 0x0007
    int 0x10
    jmp NonBootable.nextbyte
SearchBootFile:
SearchBootFile.nextDirEntry:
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
SearchBootFile.LoopFileNameEntry:
    mov al, byte ptr es:[si]
    mov byte ptr ds:[bx], al
    inc bx
    inc cx
    inc si
    xor ax, ax
    mov al, byte ptr [fileNameLength]
    cmp cx, ax
    jne SearchBootFile.LoopFileNameEntry
    mov byte ptr ds:[bx],0
    mov si, OFFSET FLAT:fileNameEntry
    push di
    mov di, OFFSET FLAT:fileName
SearchBootFile.CompareLoop:
    mov al, byte ptr [si]
    mov bl, byte ptr [di]
    cmp al, bl
    jne SearchBootFile.NotEqual
    and al, al
    jz SearchBootFile.compareDone
    inc di
    inc si
    jmp SearchBootFile.CompareLoop
SearchBootFile.NotEqual:
    stc
    jmp SearchBootFile.compareEnd
SearchBootFile.compareDone:
    clc
SearchBootFile.compareEnd:
    pop di
    jnc SearchBootFile.nextsector
    xor cx, cx
    mov cl, byte ptr [directoryEntrySize]
    add di, cx
    cmp byte ptr es:[di],0
    je NonBootable
    xor cx, cx
    mov bx, OFFSET FLAT:fileNameEntry
SearchBootFile.ClearFileNameEntry:
    mov byte ptr ds:[bx],0
    inc bx
    inc cx
    cmp cx, 254
    jb SearchBootFile.ClearFileNameEntry
    mov byte ptr ds:[bx],0
    jmp SearchBootFile.nextDirEntry
SearchBootFile.nextsector:
    mov eax, dword ptr [fileSector]
    mov dword ptr [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.start_absolute_sector], eax
    mov eax, dword ptr [fileSize]
    xor edx, edx
    mov ebx, 2048
    div ebx
    inc eax
    mov [diskAddressPacket+DISK_ADDRESS_PACKET_STRUC.sectors_to_read],AX
    mov dl, byte ptr [bootdrive]
    mov ah,0x42
    mov si, OFFSET FLAT:diskAddressPacket
    int 0x13
    jc NonBootable
    mov dl,byte ptr [bootdrive]
    jmp 0x0070:0x0000

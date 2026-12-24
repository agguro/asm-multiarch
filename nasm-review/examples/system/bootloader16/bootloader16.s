# Source: nasm-archive/examples/system/bootloader16/bootloader16.asm
# Copyright (C) 2006 - 2013 MikeOS Developers -- see doc/LICENSE.TXT
__start:
.intel_syntax noprefix
.code16
    jmp bootloader_start
    nop
OEMLabel:
    .ascii "BOOTDISK"
BytesPerSector:
    .short 512
SectorsPerCluster:
    .byte 1
ReservedForBoot:
    .short 1
NumberOfFats:
    .byte 2
RootDirEntries:
    .short 224
LogicalSectors:
    .short 2880
MediumByte:
    .byte 0x0F0
SectorsPerFat:
    .short 9
SectorsPerTrack:
    .short 18
Sides:
    .short 2
HiddenSectors:
    .long 0
LargeSectors:
    .long 0
DriveNo:
    .short 0
Signature:
    .byte 41
VolumeID:
    .long 0x00000000
VolumeLabel:
    .ascii "BOOTDISK   "
FileSystem:
    .ascii "FAT12   "
bootloader_start:
    mov ax, 0x07C0
    add ax, 544
    cli
    mov ss, ax
    mov sp, 4096
    sti
    mov ax, 0x07C0
    mov ds, ax
    cmp dl, 0
    je no_change
    mov [bootdev], dl
    mov ah, 8
    int 0x13
    jc fatal_disk_error
    and cx, 0x3F
    mov [SectorsPerTrack], cx
    movzx dx, dh
    add dx, 1
    mov [Sides], dx
no_change:
    mov eax, 0
floppy_ok:
    mov ax, 19
    call l2hts
    mov si, OFFSET FLAT:buffer
    mov bx, ds
    mov es, bx
    mov bx, si
    mov ah, 2
    mov al, 14
    pusha
read_root_dir:
    popa
    pusha
    stc
    int 0x13
    jnc search_dir
    call reset_floppy
    jnc read_root_dir
    jmp reboot
search_dir:
    popa
    mov ax, ds
    mov es, ax
    mov di, OFFSET FLAT:buffer
    mov cx, word ptr [RootDirEntries]
    mov ax, 0
next_root_entry:
    xchg cx, dx
    mov si, OFFSET FLAT:kern_filename
    mov cx, 11
    rep cmpsb
    je found_file_to_load
    add ax, 32
    mov di, OFFSET FLAT:buffer
    add di, ax
    xchg dx, cx
    loop next_root_entry
    mov si, OFFSET FLAT:file_not_found
    call print_string
    jmp reboot
found_file_to_load:
    mov ax, word ptr es:[di+0x0F]
    mov word ptr [cluster], ax
    mov ax, 1
    call l2hts
    mov di, OFFSET FLAT:buffer
    mov bx, di
    mov ah, 2
    mov al, 9
    pusha
read_fat:
    popa
    pusha
    stc
    int 0x13
    jnc read_fat_ok
    call reset_floppy
    jnc read_fat
fatal_disk_error:
    mov si, OFFSET FLAT:disk_error
    call print_string
    jmp reboot
read_fat_ok:
    popa
    mov ax, 0x2000
    mov es, ax
    mov bx, 0
    mov ah, 2
    mov al, 1
    push ax
load_file_sector:
    mov ax, word ptr [cluster]
    add ax, 31
    call l2hts
    mov ax, 0x2000
    mov es, ax
    mov bx, word ptr [pointer]
    pop ax
    push ax
    stc
    int 0x13
    jnc calculate_next_cluster
    call reset_floppy
    jmp load_file_sector
calculate_next_cluster:
    mov ax, [cluster]
    mov dx, 0
    mov bx, 3
    mul bx
    mov bx, 2
    div bx
    mov si, OFFSET FLAT:buffer
    add si, ax
    mov ax, word ptr ds:[si]
    or dx, dx
    jz even
odd:
    shr ax, 4
    jmp next_cluster_cont
even:
    and ax, 0x0FFF
next_cluster_cont:
    mov word ptr [cluster], ax
    cmp ax, 0x0FF8
    jae end
    add word ptr [pointer], 512
    jmp load_file_sector
end:
    pop ax
    mov dl, byte ptr [bootdev]
    jmp 0x2000:0x0000
reboot:
    mov ax, 0
    int 0x16
    mov ax, 0
    int 0x19
print_string:
    pusha
    mov ah, 0x0E
print_string.repeat:
    lodsb
    cmp al, 0
    je print_string.done
    int 0x10
    jmp print_string.repeat
print_string.done:
    popa
    ret
reset_floppy:
    push ax
    push dx
    mov ax, 0
    mov dl, byte ptr [bootdev]
    stc
    int 0x13
    pop dx
    pop ax
    ret
l2hts:
    push bx
    push ax
    mov bx, ax
    mov dx, 0
    div word ptr [SectorsPerTrack]
    add dl, 0x01
    mov cl, dl
    mov ax, bx
    mov dx, 0
    div word ptr [SectorsPerTrack]
    mov dx, 0
    div word ptr [Sides]
    mov dh, dl
    mov ch, al
    pop ax
    pop bx
    mov dl, byte ptr [bootdev]
    ret
kern_filename:
    .ascii "KERNEL  BIN"
disk_error:
    .ascii "Floppy error! Press any key..."
    .byte 0
file_not_found:
    .ascii "KERNEL.BIN not found!"
    .byte 0
bootdev:
    .byte 0
cluster:
    .short 0
pointer:
    .short 0
    .zero (510-(.-__start))
    .short 0x0AA55
buffer:

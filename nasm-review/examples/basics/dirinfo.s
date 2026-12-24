# Source: nasm-archive/examples/basics/dirinfo.asm
# description: displays directory entries information of the current working directory
.intel_syntax noprefix
.code64
.set __field, 0
.equ DIRENT64_STRUC, __field
.equ DIRENT64_STRUC.d_ino, __field
.set __field, __field + 8*(1)
.equ DIRENT64_STRUC.d_off, __field
.set __field, __field + 8*(1)
.equ DIRENT64_STRUC.d_reclen, __field
.set __field, __field + 2*(1)
.equ DIRENT64_STRUC.d_type, __field
.set __field, __field + 1*(1)
.equ DIRENT64_STRUC.d_name, __field
.set __field, __field + 1*(256)
.equ DIRENT64_STRUC_size, (__field-DIRENT64_STRUC)

.section .text
__base.text:
.set __field, 0
.equ STAT_STRUC, __field
.equ STAT_STRUC.st_dev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ino, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_nlink, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mod, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_uid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_gid, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_rdev, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._pad1, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_size, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_blksize, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC._pad2, __field
.set __field, __field + 4*(1)
.equ STAT_STRUC.st_blocks, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_atime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_mtime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC.st_ctime_nsec, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused1, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused2, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC._unused3, __field
.set __field, __field + 8*(1)
.equ STAT_STRUC_size, (__field-STAT_STRUC)

.section .text

.section .bss
__base.bss:
buffer:
    .zero 1*(1024)
.equ buffer.len, .-buffer

.section .data
__base.data:
dirent:
__macro11_strucstart:
.if ((DIRENT64_STRUC.d_ino-DIRENT64_STRUC)-(.-__macro11_strucstart))
    .zero ((DIRENT64_STRUC.d_ino-DIRENT64_STRUC)-(.-__macro11_strucstart))
.endif
    .quad 0
.if ((DIRENT64_STRUC.d_off-DIRENT64_STRUC)-(.-__macro11_strucstart))
    .zero ((DIRENT64_STRUC.d_off-DIRENT64_STRUC)-(.-__macro11_strucstart))
.endif
    .quad 0
.if ((DIRENT64_STRUC.d_reclen-DIRENT64_STRUC)-(.-__macro11_strucstart))
    .zero ((DIRENT64_STRUC.d_reclen-DIRENT64_STRUC)-(.-__macro11_strucstart))
.endif
    .short 0
.if ((DIRENT64_STRUC.d_type-DIRENT64_STRUC)-(.-__macro11_strucstart))
    .zero ((DIRENT64_STRUC.d_type-DIRENT64_STRUC)-(.-__macro11_strucstart))
.endif
    .byte 0
.if ((DIRENT64_STRUC.d_name-DIRENT64_STRUC)-(.-__macro11_strucstart))
    .zero ((DIRENT64_STRUC.d_name-DIRENT64_STRUC)-(.-__macro11_strucstart))
.endif
.if (256)
    .zero (256)
.endif
.if (DIRENT64_STRUC_size-(.-__macro11_strucstart))
    .zero (DIRENT64_STRUC_size-(.-__macro11_strucstart))
.endif
path:
    .ascii "."
fd:
    .quad 0
nread:
    .quad 0
spacer:
spacer.7:
    .ascii " "
spacer.6:
    .ascii " "
spacer.5:
    .ascii " "
spacer.4:
    .ascii " "
spacer.3:
    .ascii " "
spacer.2:
    .ascii " "
spacer.1:
    .ascii " "
    .byte 0
col:
    .ascii "|"
    .byte 0
line:
.rept 105
    .ascii "-"
.endr
    .byte 10
    .byte 0
tableheader:
.rept 5
    .ascii " "
.endr
    .ascii "inode"
.rept 8
    .ascii " "
.endr
    .ascii "|"
.rept 3
    .ascii " "
.endr
    .ascii "next entry"
.rept 5
    .ascii " "
.endr
    .ascii "|"
.rept 2
    .ascii " "
.endr
    .ascii "record length"
.rept 2
    .ascii " "
.endr
    .ascii "|"
.rept 7
    .ascii " "
.endr
    .ascii "filetype"
.rept 13
    .ascii " "
.endr
    .ascii "|"
.rept 2
    .ascii " "
.endr
    .ascii "filename"
.rept 2
    .ascii " "
.endr
    .byte 10
    .byte 0
totallength:
.rept 24
    .ascii " "
.endr
    .ascii "Total length |"
.rept 2
    .ascii " "
    .byte 0
.endr

.section .text
.global _start
_start:
    mov esi, 0 | 65536
    mov rdi, OFFSET FLAT:path
    mov eax, 2
    syscall
    and rax,rax
    js Exit
    mov qword ptr [fd],rax
    mov rdx, OFFSET FLAT:buffer.len
    mov rsi, OFFSET FLAT:buffer
    mov rdi, qword ptr [fd]
    mov eax, 217
    syscall
    and rax,rax
    jle Close
    mov qword ptr [nread],rax
    mov rsi, OFFSET FLAT:line
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:tableheader
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:line
    call String.ToSTDOUT
    xor rdx,rdx
_start.repeat:
    mov rbx, OFFSET FLAT:buffer
    add rbx,rdx
    xor rcx,rcx
    mov rsi,rbx
    add rbx,16
    mov cx,word ptr [rbx]
    mov rdi, OFFSET FLAT:dirent
    cld
    rep movsb
    push rdx
    mov rsi, OFFSET FLAT:spacer.1
    call String.ToSTDOUT
    mov rax,qword ptr [dirent+DIRENT64_STRUC.d_ino]
    call Register.64bitsToHex
    mov rsi,rax
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.1
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:col
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.1
    call String.ToSTDOUT
    mov rax,qword ptr [dirent+DIRENT64_STRUC.d_off]
    call Register.64bitsToHex
    mov rsi,rax
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.1
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:col
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.6
    call String.ToSTDOUT
    mov ax,word ptr [dirent+DIRENT64_STRUC.d_reclen]
    call Register.16bitsToHex
    mov rsi,rax
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.7
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:col
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.2
    call String.ToSTDOUT
    mov al,byte ptr [dirent+DIRENT64_STRUC.d_type]
    call Register.8bitsToHex
    mov rsi,rax
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.4
    call String.ToSTDOUT
    mov al,byte ptr [dirent+DIRENT64_STRUC.d_type]
    call Entry.GetType
    mov rsi,qword ptr [rax]
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.2
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:col
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:spacer.2
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:dirent+DIRENT64_STRUC.d_name
    call String.ToSTDOUT
    mov al,0x0A
    call Character.ToSTDOUT
    pop rdx
    add dx,word ptr [dirent+DIRENT64_STRUC.d_reclen]
    mov rax,qword ptr [nread]
    cmp rdx,rax
    jl _start.repeat
    mov rsi, OFFSET FLAT:line
    call String.ToSTDOUT
    mov rsi, OFFSET FLAT:totallength
    call String.ToSTDOUT
    mov rax,qword ptr [nread]
    call Register.64bitsToHex
    mov rsi, rax
    call String.ToSTDOUT
    mov al,10
    call Character.ToSTDOUT
Close:
    mov rdi, OFFSET FLAT:fd
    mov eax, 3
    syscall
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
Entry:
Entry.GetType:

.section .data
FileType:
FileType.Unknown:
    .ascii "unknown           "
    .byte 0
FileType.Fifo:
    .ascii "named pipe        "
    .byte 0
FileType.Character:
    .ascii "character device  "
    .byte 0
FileType.Directory:
    .ascii "directory         "
    .byte 0
FileType.Block:
    .ascii "block device      "
    .byte 0
FileType.Regular:
    .ascii "regular file      "
    .byte 0
FileType.Link:
    .ascii "symbolic link     "
    .byte 0
FileType.Socket:
    .ascii "unix domain socket"
    .byte 0
FileType.Without:
    .ascii "entry without type"
    .byte 0
FileType.Table:
    .quad FileType.Unknown
    .quad FileType.Regular
    .quad FileType.Directory
    .quad FileType.Socket
    .quad FileType.Character
    .quad FileType.Link
    .quad FileType.Block
    .quad FileType.Without
    .quad FileType.Fifo

.section .text
    and rax,0x0F
    mov ah,al
    and ah,0x55
    shl ah,1
    and al,0xAA
    shr al,1
    or al,ah
    mov ah,al
    and ah,0x33
    shl ah,2
    and al,0xCC
    shr al,2
    or al,ah
    xor ah,ah
    shl rax,3
    add rax, OFFSET FLAT:FileType.Table
    ret
Register:

.section .bss
Register.hexbuffer:
    .zero 1*(16)
Register.dummy:
    .zero 1*(1)

.section .text
Register.64bitsToHex:
    mov rcx,16
    mov rdi, OFFSET FLAT:Register.hexbuffer
    jmp Register.convert
Register.16bitsToHex:
    mov rcx,4
    mov rdi, OFFSET FLAT:Register.hexbuffer+24
    and rax,0x0FFFF
    ror rax,16
    jmp Register.convert
Register.8bitsToHex:
    mov rcx,2
    mov rdi, OFFSET FLAT:Register.hexbuffer+30
    and rax,0x0FF
    ror rax,8
    jmp Register.convert
Register.convert:
    push rdi
    mov rdx, rax
    xor rax, rax
    cld
Register.repeat:
    rol rdx,4
    mov al,dl
    and al,0x0F
    cmp al,9
    jbe Register.toascii
    add al,7
Register.toascii:
    add al,48
    stosb
    loop Register.repeat
    pop rax
    ret
String:
String.ToSTDOUT:
    cld
String.repeat:
    lodsb
    and al,al
    jz String.done
    push rsi
    call Character.ToSTDOUT
    pop rsi
    jmp String.repeat
String.done:
    ret
Character:

.section .bss
Character.charbuffer:
    .zero 1*(1)

.section .text
Character.ToSTDOUT:
    mov byte ptr [Character.charbuffer],al
    mov edx, 1
    mov rsi, OFFSET FLAT:Character.charbuffer
    mov edi, 1
    mov eax, 1
    syscall
    ret

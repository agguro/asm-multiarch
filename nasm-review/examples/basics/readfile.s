# Source: nasm-archive/examples/basics/readfile.asm
# description: shows the contents of a file in plain text
.intel_syntax noprefix
.code64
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
__base.text:

.section .bss
__base.bss:
data:
    .zero 1*(1)
charBuffer:

.section .data
__base.data:
usageMessage:
    .ascii "usage: readfile filename"
    .byte 10
.equ usageMessage.length, .-usageMessage
errorMessage:
    .ascii "The program terminated with error: 0x"
.equ errorMessage.length, .-errorMessage
crlf:
    .byte 10

.section .data
stat:
__macro9_strucstart:
.if ((STAT_STRUC.st_dev-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_dev-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ino-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_ino-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_nlink-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_nlink-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mod-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_mod-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_uid-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_uid-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_gid-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_gid-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_rdev-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_rdev-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._pad1-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC._pad1-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_size-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_size-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_blksize-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_blksize-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC._pad2-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC._pad2-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_blocks-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_blocks-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_atime-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_atime-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_atime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_atime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mtime-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_mtime-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mtime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_mtime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ctime-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_ctime-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ctime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC.st_ctime_nsec-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused1-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC._unused1-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused2-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC._unused2-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused3-STAT_STRUC)-(.-__macro9_strucstart))
    .zero ((STAT_STRUC._unused3-STAT_STRUC)-(.-__macro9_strucstart))
.endif
    .quad 0
.if (STAT_STRUC_size-(.-__macro9_strucstart))
    .zero (STAT_STRUC_size-(.-__macro9_strucstart))
.endif

.section .text
.global _start
_start:
    pop rax
    pop rax
    pop rcx
    jz showUsage
    pop rax
    or rax,rax
    jnz showUsage
OpenFile:
    xor rsi, rsi
    mov rdi, rcx
    mov eax, 2
    syscall
    cmp rax,0
    jl Error
    push rax
ReadTheFileSpec:
    pop rdi
    push rdi
    mov rsi, OFFSET FLAT:stat
    mov eax, 5
    syscall
    mov rcx,qword ptr [stat+STAT_STRUC.st_size]
ReadFileContents:
    push rcx
    mov rsi, OFFSET FLAT:charBuffer
    mov rdx,1
    mov eax, 0
    syscall
    call Print
    pop rcx
    dec rcx
    cmp rcx,0
    jne ReadFileContents
    call PrintCRLF
CloseFile:
    pop rdi
    mov eax, 3
    syscall
    jmp Exit
showUsage:
    mov rsi, OFFSET FLAT:usageMessage
    mov rdx, OFFSET FLAT:usageMessage.length
    call Print
    jmp Exit
Error:
    mov rsi, OFFSET FLAT:errorMessage
    mov rdx, OFFSET FLAT:errorMessage.length
    call Print
    neg rax
    xor rcx,rcx
getNextBits:
    inc rcx
    cmp rcx,17
    je ErrorEnd
    xor rdx,rdx
    rcl rax,1
    rcl rdx,1
    rcl rax,1
    rcl rdx,1
    rcl rax,1
    rcl rdx,1
    rcl rax,1
    rcl rdx,1
    cmp byte ptr [data],1
    je skipZeroCheck
    cmp dl,0
    jz getNextBits
    mov byte ptr [data],1
skipZeroCheck:
    cmp dl,9
    jle toASCII
    add dl,7
toASCII:
    add dl,48
    mov byte ptr [charBuffer],dl
    mov rsi, OFFSET FLAT:charBuffer
    mov rdx,1
    call Print
    jmp getNextBits
ErrorEnd:
    call PrintCRLF
    jmp Exit
Print:
    push rax
    push rdi
    push rcx
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    pop rdi
    pop rax
    ret
PrintCRLF:
    mov rsi, OFFSET FLAT:crlf
    mov rdx,1
    call Print
    ret
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall

# Source: nasm-archive/examples/common-gateway-interface/downloadfile.asm
# Description:   cgi program to download a file (logo.png in this example).
.intel_syntax noprefix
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
.set __field, 0
.equ FLOCK_STRUC, __field
.equ FLOCK_STRUC.l_type, __field
.set __field, __field + 2*(1)
.equ FLOCK_STRUC.l_whence, __field
.set __field, __field + 2*(1)
.equ FLOCK_STRUC.l_start, __field
.set __field, __field + 8*(1)
.equ FLOCK_STRUC.l_len, __field
.set __field, __field + 8*(1)
.equ FLOCK_STRUC.l_pid, __field
.set __field, __field + 4*(1)
.equ FLOCK_STRUC_size, (__field-FLOCK_STRUC)

.section .text
.set __field, 0
.equ F_OWNER_EX_STRUC, __field
.equ F_OWNER_EX_STRUC.type, __field
.set __field, __field + 8*(1)
.equ F_OWNER_EX_STRUC.pid, __field
.set __field, __field + 8*(1)
.equ F_OWNER_EX_STRUC_size, (__field-F_OWNER_EX_STRUC)

.section .text
.code64

.section .rodata
__base.rodata:
httpheader:
    .ascii "Content-type: application/octet-stream"
    .byte 10
    .ascii "Content-Disposition: attachment; filename=\"logo.png\""
    .byte 10
    .byte 10
.equ httpheader.length, .-httpheader
response:
    .ascii "Content-type: text/html"
    .byte 10
    .byte 10
    .ascii "<span>the file was not found</span>"
    .byte 10
.equ response.length, .-response
filename:
    .ascii "logo.png"
    .byte 0
errorfile:
    .ascii "[downloadfile] $[CGIROOT]/logo.png not found error"
    .byte 10
.equ errorfile.length, .-errorfile
errorNoMemory:
    .ascii "[downloadfile error] out of memory error"
    .byte 10
.equ errorNoMemory.length, .-errorNoMemory

.section .data
__base.data:
stat:
__macro14_strucstart:
.if ((STAT_STRUC.st_dev-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_dev-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ino-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_ino-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_nlink-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_nlink-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mod-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_mod-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_uid-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_uid-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_gid-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_gid-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_rdev-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_rdev-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._pad1-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC._pad1-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_size-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_size-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_blksize-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_blksize-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC._pad2-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC._pad2-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .long 0
.if ((STAT_STRUC.st_blocks-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_blocks-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_atime-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_atime-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_atime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_atime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mtime-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_mtime-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_mtime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_mtime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ctime-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_ctime-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC.st_ctime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC.st_ctime_nsec-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused1-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC._unused1-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused2-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC._unused2-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if ((STAT_STRUC._unused3-STAT_STRUC)-(.-__macro14_strucstart))
    .zero ((STAT_STRUC._unused3-STAT_STRUC)-(.-__macro14_strucstart))
.endif
    .quad 0
.if (STAT_STRUC_size-(.-__macro14_strucstart))
    .zero (STAT_STRUC_size-(.-__macro14_strucstart))
.endif

.section .text
.global _start
_start:
    xor rsi, rsi
    mov rdi, OFFSET FLAT:filename
    mov eax, 2
    syscall
    and rax,rax
    js _start.error
    mov r15,rax
    mov rsi, OFFSET FLAT:stat
    mov rdi, r15
    mov eax, 5
    syscall
    xor rdi, rdi
    mov eax, 12
    syscall
    and rax,rax
    jle _start.errormemory
    mov r14,rax
    add rax,qword ptr [stat+STAT_STRUC.st_size]
    mov rdi, rax
    mov eax, 12
    syscall
    cmp rax,rdi
    jne _start.error
    mov rdx, qword ptr [stat+STAT_STRUC.st_size]
    mov rsi, r14
    mov rdi, r15
    mov eax, 0
    syscall
    mov rdi, r15
    mov eax, 3
    syscall
    mov rdx, OFFSET FLAT:httpheader.length
    mov rsi, OFFSET FLAT:httpheader
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, qword ptr [stat+STAT_STRUC.st_size]
    mov rsi, r14
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi, r14
    mov eax, 12
    syscall
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
_start.errormemory:
    mov rsi, OFFSET FLAT:errorNoMemory
    mov rdx, OFFSET FLAT:errorNoMemory.length
    jmp _start.tologfile
_start.error:
    mov rsi, OFFSET FLAT:response
    mov rdx, OFFSET FLAT:response.length
    mov edi, 1
    mov eax, 1
    syscall
    mov rsi, OFFSET FLAT:errorfile
    mov rdx, OFFSET FLAT:errorfile.length
_start.tologfile:
    mov edi, 1
    mov eax, 1
    syscall
    jmp _start.exit

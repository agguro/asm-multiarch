# Source: nasm-archive/libraries/source/c/ftok.asm
# description: This is the assembler version of the c/c++ function ftok.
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

.section .text
.global ftok
ftok:
    push rbx
    push rdi
    push rsi
    push r8
    mov r8,rsi
    xor rsi, rsi
    mov eax, 2
    syscall
    and rax,rax
    js ftok.done
    mov rsi, OFFSET FLAT:stat
    mov rdi, rax
    mov eax, 5
    syscall
    and rax,rax
    js ftok.done
    mov rax,qword ptr [stat+STAT_STRUC.st_ino]
    and rax,0xFFFF
    mov rbx,qword ptr [stat+STAT_STRUC.st_dev]
    and rbx,0xFF
    shl rbx,16
    or rax,rbx
    and r8,0xFF
    shl r8,24
    or rax,r8
ftok.done:
    pop r8
    pop rsi
    pop rdi
    pop rbx
    ret

.section .bss
__base.bss:
stat:
    .zero 1*(STAT_STRUC_size)

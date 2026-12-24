# Source: nasm-archive/projects/redirect-stdout-and-stderr/extxterm.asm
# description: redirect stderr to a separate terminal, xterm in this example.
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
stderrchildpid:
    .zero 8*(1)
stdoutchildpid:
    .zero 8*(1)
fdfifo:
    .zero 8*(1)
buffer:
    .zero 1*(1024)
.equ buffer.len, .-buffer
nbytesread:
    .zero 8*(1)
fdterm:
    .zero 8*(1)
oldstdout:
    .zero 8*(1)
oldstderr:
    .zero 8*(1)

.section .rodata
__base.rodata:
mknoderror:
    .ascii "mknod error"
    .byte 10
.equ mknoderror.len, .-mknoderror
forkerror:
    .ascii "fork error"
    .byte 10
.equ forkerror.len, .-forkerror
execveerror:
    .ascii "execve error(not expected)"
    .byte 10
.equ execveerror.len, .-execveerror
wait4error:
    .ascii "wait4 error"
    .byte 10
.equ wait4error.len, .-wait4error
fifobuffer:
    .ascii "/tmp/xterm_fifo"
    .byte 0
command:
    .ascii "/usr/bin/xterm"
    .byte 0
arg:
arg.1:
    .ascii "/usr/bin/xterm"
    .byte 0
arg.2:
    .ascii "-fa"
    .byte 0
arg.3:
    .ascii "DejaVu Sans Mono"
    .byte 0
arg.4:
    .ascii "-fs"
    .byte 0
arg.5:
    .ascii "11"
    .byte 0
arg.6:
    .ascii "-hold"
    .byte 0
arg.7:
    .ascii "-title"
    .byte 0
arg.8:
    .ascii "TERMINAL"
    .byte 0
arg.9:
    .ascii "-e"
    .byte 0
arg.10:
    .ascii "sh"
    .byte 0
arg.11:
    .ascii "-c"
    .byte 0
arg.12:
    .ascii "tty > /tmp/xterm_fifo;trap \\\"\\\" INT QUIT TSTP;exec<&-;exec>&-;while :;do sleep 3600;done"
    .byte 0
argp:
    .quad arg.1
    .quad arg.2
    .quad arg.3
    .quad arg.4
    .quad arg.5
    .quad arg.6
    .quad arg.7
    .quad arg.8
    .quad arg.9
    .quad arg.10
    .quad arg.11
    .quad arg.12
    .quad 0
env:
env.1:
    .ascii "DISPLAY=:0"
    .byte 0
env.2:
    .ascii "PATH=/bin:/usr/bin"
    .byte 0
envp:
    .quad env.1
    .quad env.2
    .quad 0
stderrmsg:
    .ascii "stderr: message received"
    .byte 0x0A
.equ stderrmsg.len, .-stderrmsg
stdoutmsg:
    .ascii "stdout: message received"
    .byte 0x0A
.equ stdoutmsg.len, .-stdoutmsg

.section .text
.global _start
_start:
    xor rdx, rdx
    mov esi, 4096 | 00400 | 00200
    mov rdi, OFFSET FLAT:fifobuffer
    mov eax, 133
    syscall
    and rax,rax
    jz _start.startfork
    cmp rax,-17
    jne _start.mknoderror
_start.startfork:
    mov eax, 57
    syscall
    mov [stderrchildpid],rax
    and rax,rax
    js _start.forkerror
    jnz _start.parent
_start.stderrchild:
    mov rdx, OFFSET FLAT:envp
    mov rsi, OFFSET FLAT:argp
    mov rdi, OFFSET FLAT:command
    mov eax, 59
    syscall
    and rax,rax
    js _start.execveerror
    jmp _start.exit
_start.stdoutchild:
_start.parent:
    xor rdx, rdx
    mov esi, 0666
    mov rdi, OFFSET FLAT:fifobuffer
    mov eax, 2
    syscall
    and rax,rax
    js _start.openerror
    mov [fdfifo],rax
    mov rdx, OFFSET FLAT:buffer.len
    mov rsi, OFFSET FLAT:buffer
    mov rdi, [fdfifo]
    mov eax, 0
    syscall
    and rax,rax
    js _start.readerror
    jz _start.commerror
    mov [nbytesread],rax
    mov rdi, [fdfifo]
    mov eax, 3
    syscall
    and rax,rax
    js _start.closeerror
    mov rdi, OFFSET FLAT:fifobuffer
    mov eax, 87
    syscall
    js _start.unlinkerror
    mov rax, OFFSET FLAT:buffer
    add rax,[nbytesread]
    dec rax
    mov byte ptr [rax],0
    mov edx, 1
    mov esi, 00666
    mov rdi, OFFSET FLAT:buffer
    mov eax, 2
    syscall
    js _start.openerror
    mov [fdterm],rax
    mov edi, 2
    mov eax, 3
    syscall
    mov rdi, [fdterm]
    mov eax, 32
    syscall
    mov rdi, [fdterm]
    mov eax, 3
    syscall
    mov rdx, OFFSET FLAT:stderrmsg.len
    mov rsi, OFFSET FLAT:stderrmsg
    mov edi, 2
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:stdoutmsg.len
    mov rsi, OFFSET FLAT:stdoutmsg
    mov edi, 1
    mov eax, 1
    syscall
    xor r10, r10
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    and rax,rax
    js _start.waiterror
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
_start.unlinkerror:
_start.writeerror:
_start.commerror:
_start.closeerror:
_start.readerror:
_start.openerror:
_start.waiterror:
_start.execveerror:
_start.forkerror:
_start.mknoderror:
_start.errexit:
    mov edi, 1
    mov eax, 60
    syscall

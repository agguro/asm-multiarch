# Source: nasm-archive/examples/interprocess-communication/forkdemo.asm
# description:  This is my first attempt to play around with the fork syscall.
.intel_syntax noprefix
.code64
.set __field, 0
.equ STRUC_TIMESPEC, __field
.equ STRUC_TIMESPEC.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC.tv_nsec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMESPEC_size, (__field-STRUC_TIMESPEC)

.section .text
__base.text:
.set __field, 0
.equ STRUC_TIMEVAL, __field
.equ STRUC_TIMEVAL.tv_sec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL.tv_usec, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEVAL_size, (__field-STRUC_TIMEVAL)

.section .text
.set __field, 0
.equ STRUC_TIMEZONE, __field
.equ STRUC_TIMEZONE.tz_minuteswest, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE.tz_dsttime, __field
.set __field, __field + 8*(1)
.equ STRUC_TIMEZONE_size, (__field-STRUC_TIMEZONE)

.section .text
.set __field, 0
.equ PROCESS_STRUC, __field
.equ PROCESS_STRUC.address, __field
.set __field, __field + 8*(1)
.equ PROCESS_STRUC.PID, __field
.set __field, __field + 8*(1)
.equ PROCESS_STRUC.pidok, __field
.set __field, __field + 1*(1)
.equ PROCESS_STRUC.timer, __field
.set __field, __field + 8*(1)
.equ PROCESS_STRUC.iterations, __field
.set __field, __field + 8*(1)
.equ PROCESS_STRUC_size, (__field-PROCESS_STRUC)

.section .text

.section .bss
__base.bss:

.section .rodata
__base.rodata:
sClearScreen:
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[2J"
    .byte 0x1B
    .ascii "[?25l"
.equ sClearScreen.len, .-sClearScreen
sParentWaiting:
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[30C(waiting for childs to finish)"
    .byte 0x1B
    .ascii "[H"
.equ sParentWaiting.len, .-sParentWaiting
sAllChildsDone:
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[30CAll childs are done, program terminated."
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[3B"
    .byte 0x1B
    .ascii "[?25h"
.equ sAllChildsDone.len, .-sAllChildsDone
sError:
    .ascii "An error occured"
    .byte 10
.equ sError.len, .-sError

.section .data
__base.data:
sParent:
    .byte 0x1B
    .ascii "[HParent: [PID: "
sParent.pID:
.if (20)
    .zero (20)
.endif
    .ascii "] "
sParent.buffer:
    .ascii "0"
    .byte 0
    .byte 0
    .byte 0
    .byte 0x1B
    .ascii "[H"
.equ sParent.len, .-sParent
sChild1:
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[1BChild1: [PID: "
sChild1.pID:
.if (20)
    .zero (20)
.endif
    .ascii "] "
sChild1.buffer:
    .ascii "0"
    .byte 0
    .byte 0
    .byte 0
    .byte 0x1B
    .ascii "[H"
.equ sChild1.len, .-sChild1
sChild2:
    .byte 0x1B
    .ascii "[H"
    .byte 0x1B
    .ascii "[2BChild2: [PID: "
sChild2.pID:
.if (20)
    .zero (20)
.endif
    .ascii "] "
sChild2.buffer:
    .ascii "0"
    .byte 0
    .byte 0
    .byte 0
    .byte 0x1B
    .ascii "[H"
.equ sChild2.len, .-sChild2
timerParent:
__macro19_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro19_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro19_strucstart))
.endif
    .quad 1
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro19_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro19_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro19_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro19_strucstart))
.endif
Parent:
__macro24_strucstart:
.if ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro24_strucstart))
    .zero ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro24_strucstart))
.endif
    .quad parentProcess
.if ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro24_strucstart))
    .zero ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro24_strucstart))
.endif
    .quad 0
.if ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro24_strucstart))
    .zero ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro24_strucstart))
.endif
    .byte 0
.if ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro24_strucstart))
    .zero ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro24_strucstart))
.endif
    .quad timerParent
.if ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro24_strucstart))
    .zero ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro24_strucstart))
.endif
    .quad 15
.if (PROCESS_STRUC_size-(.-__macro24_strucstart))
    .zero (PROCESS_STRUC_size-(.-__macro24_strucstart))
.endif
timerChild1:
__macro34_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro34_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro34_strucstart))
.endif
    .quad 0
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro34_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro34_strucstart))
.endif
    .quad 500000000
.if (STRUC_TIMESPEC_size-(.-__macro34_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro34_strucstart))
.endif
Child1:
__macro39_strucstart:
.if ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro39_strucstart))
    .zero ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro39_strucstart))
.endif
    .quad child1Process
.if ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro39_strucstart))
    .zero ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro39_strucstart))
.endif
    .quad 0
.if ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro39_strucstart))
    .zero ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro39_strucstart))
.endif
    .byte 0
.if ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro39_strucstart))
    .zero ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro39_strucstart))
.endif
    .quad timerChild1
.if ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro39_strucstart))
    .zero ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro39_strucstart))
.endif
    .quad 21
.if (PROCESS_STRUC_size-(.-__macro39_strucstart))
    .zero (PROCESS_STRUC_size-(.-__macro39_strucstart))
.endif
timerChild2:
__macro49_strucstart:
.if ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro49_strucstart))
    .zero ((STRUC_TIMESPEC.tv_sec-STRUC_TIMESPEC)-(.-__macro49_strucstart))
.endif
    .quad 2
.if ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro49_strucstart))
    .zero ((STRUC_TIMESPEC.tv_nsec-STRUC_TIMESPEC)-(.-__macro49_strucstart))
.endif
    .quad 0
.if (STRUC_TIMESPEC_size-(.-__macro49_strucstart))
    .zero (STRUC_TIMESPEC_size-(.-__macro49_strucstart))
.endif
Child2:
__macro54_strucstart:
.if ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro54_strucstart))
    .zero ((PROCESS_STRUC.address-PROCESS_STRUC)-(.-__macro54_strucstart))
.endif
    .quad child2Process
.if ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro54_strucstart))
    .zero ((PROCESS_STRUC.PID-PROCESS_STRUC)-(.-__macro54_strucstart))
.endif
    .quad 0
.if ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro54_strucstart))
    .zero ((PROCESS_STRUC.pidok-PROCESS_STRUC)-(.-__macro54_strucstart))
.endif
    .byte 0
.if ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro54_strucstart))
    .zero ((PROCESS_STRUC.timer-PROCESS_STRUC)-(.-__macro54_strucstart))
.endif
    .quad timerChild2
.if ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro54_strucstart))
    .zero ((PROCESS_STRUC.iterations-PROCESS_STRUC)-(.-__macro54_strucstart))
.endif
    .quad 15
.if (PROCESS_STRUC_size-(.-__macro54_strucstart))
    .zero (PROCESS_STRUC_size-(.-__macro54_strucstart))
.endif

.section .text
.global _start
_start:
    mov rsi, OFFSET FLAT:sClearScreen
    mov rdx, OFFSET FLAT:sClearScreen.len
    call write
    mov eax, 57
    syscall
    push rax
    cmp rax, 0
    jl _start.error
    jnz _start.forkChild2
    jmp qword ptr [Child1+PROCESS_STRUC.address]
_start.forkChild2:
    mov eax, 57
    syscall
    cmp rax,0
    jl _start.error
    jnz _start.runParent
    jmp qword ptr [Child2+PROCESS_STRUC.address]
_start.runParent:
    jmp qword ptr [Parent+PROCESS_STRUC.address]
_start.error:
    mov rsi, OFFSET FLAT:sError
    mov rdx, OFFSET FLAT:sError.len
    call write
    jmp exit
parentProcess:
    cmp byte ptr [Parent+PROCESS_STRUC.pidok], 1
    je parentProcess.start
    mov eax, 39
    syscall
    mov qword ptr [Parent+PROCESS_STRUC.PID], rax
    mov rdi, OFFSET FLAT:sParent.pID
    call convertToDecimal
    mov byte ptr [Parent+PROCESS_STRUC.pidok], 1
parentProcess.start:
    mov rcx, qword ptr [Parent+PROCESS_STRUC.iterations]
parentProcess.repeat:
    mov rsi, OFFSET FLAT:sParent
    mov rdx, OFFSET FLAT:sParent.len
    call write
    mov rdi,qword ptr [Parent+PROCESS_STRUC.timer]
    call sleep
    xor byte ptr [sParent.buffer], 1
    loop parentProcess.repeat
    mov dword ptr [sParent.buffer],1701736292
    mov rsi, OFFSET FLAT:sParent
    mov rdx, OFFSET FLAT:sParent.len
    call write
    mov rsi, OFFSET FLAT:sParentWaiting
    mov rdx, OFFSET FLAT:sParentWaiting.len
    call write
    mov rcx,2
parentProcess.waitForChilds:
    call waitForChild
    loop parentProcess.waitForChilds
    mov rsi, OFFSET FLAT:sAllChildsDone
    mov rdx, OFFSET FLAT:sAllChildsDone.len
    call write
    jmp exit
child1Process:
    cmp byte ptr [Child1+PROCESS_STRUC.pidok],1
    je child1Process.start
    mov eax, 39
    syscall
    mov qword ptr [Child1+PROCESS_STRUC.PID],rax
    mov rdi, OFFSET FLAT:sChild1.pID
    call convertToDecimal
    mov byte ptr [Child1+PROCESS_STRUC.pidok],1
child1Process.start:
    mov rcx, qword ptr [Child1+PROCESS_STRUC.iterations]
child1Process.repeat:
    mov rsi, OFFSET FLAT:sChild1
    mov rdx, OFFSET FLAT:sChild1.len
    call write
    mov rdi, qword ptr [Child1+PROCESS_STRUC.timer]
    call sleep
    xor byte ptr [sChild1.buffer],1
    loop child1Process.repeat
    mov dword ptr [sChild1.buffer],1701736292
    mov rsi, OFFSET FLAT:sChild1
    mov rdx, OFFSET FLAT:sChild1.len
    call write
    jmp exit
child2Process:
    cmp byte ptr [Child2+PROCESS_STRUC.pidok],1
    je child2Process.start
    mov eax, 39
    syscall
    mov qword ptr [Child2+PROCESS_STRUC.PID],rax
    mov rdi, OFFSET FLAT:sChild2.pID
    call convertToDecimal
    mov byte ptr [Child2+PROCESS_STRUC.pidok],1
child2Process.start:
    mov rcx, qword ptr [Child2+PROCESS_STRUC.iterations]
child2Process.repeat:
    mov rsi, OFFSET FLAT:sChild2
    mov rdx, OFFSET FLAT:sChild2.len
    call write
    mov rdi, qword ptr [Child2+PROCESS_STRUC.timer]
    call sleep
    xor byte ptr [sChild2.buffer],1
    loop child2Process.repeat
    mov dword ptr [sChild2.buffer],1701736292
    mov rsi, OFFSET FLAT:sChild2
    mov rdx, OFFSET FLAT:sChild2.len
    call write
    jmp exit
waitForChild:
    push rax
    push rcx
    push rdx
    push rsi
    push rdi
    xor rcx, rcx
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rax
    ret
write:
    push rax
    push rcx
    push rdi
    mov edi, 1
    mov eax, 1
    syscall
    pop rdi
    pop rcx
    pop rax
    ret
sleep:
    push rax
    push rcx
    push rsi
    xor rsi, rsi
    mov eax, 35
    syscall
    pop rsi
    pop rcx
    pop rax
    ret
convertToDecimal:
    pushfq
    push rdi
    push rax
    push rbx
    push rdx
    add rdi,19
    mov rbx,10
    std
convertToDecimal.repeat:
    xor rdx,rdx
    idiv rbx
    xchg rax,rdx
    or al,0x30
    stosb
    xchg rax,rdx
    cmp rax,0
    jne convertToDecimal.repeat
    pop rdx
    pop rbx
    pop rax
    pop rdi
    popfq
    ret
exit:
    xor rdi, rdi
    mov eax, 60
    syscall

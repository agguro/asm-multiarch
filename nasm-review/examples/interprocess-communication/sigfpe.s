# Source: nasm-archive/examples/interprocess-communication/sigfpe.asm
# Description: Floating point exception signal handler demo
.intel_syntax noprefix
.code64
.set __field, 0
.equ SIGACTION_STRUC, __field
.equ SIGACTION_STRUC.sa_handler, __field
.set __field, __field + 8*(1)
.equ SIGACTION_STRUC.sa_flags, __field
.set __field, __field + 8*(1)
.equ SIGACTION_STRUC.sa_restorer, __field
.set __field, __field + 8*(1)
.equ SIGACTION_STRUC.sa_mask, __field
.set __field, __field + 1*(128)
.equ SIGACTION_STRUC_size, (__field-SIGACTION_STRUC)

.section .text
__base.text:
.set __field, 0
.equ SIGINFO_T_STRUC, __field
.equ SIGINFO_T_STRUC.si_signo, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC.si_errno, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC.si_code, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC.si_trapno, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC.si_pid, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_uid, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC.si_status, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_utime, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_stime, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_value, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_int, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_ptr, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_overrun, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_timerid, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_addr, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_band, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_fd, __field
.set __field, __field + 8*(1)
.equ SIGINFO_T_STRUC.si_addr_lsb, __field
.set __field, __field + 4*(1)
.equ SIGINFO_T_STRUC_size, (__field-SIGINFO_T_STRUC)

.section .text
.set __field, 0
.equ SIGCONTEXT_STRUC, __field
.equ SIGCONTEXT_STRUC.r8, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r9, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r10, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r11, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r12, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r13, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r14, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.r15, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rdi, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rsi, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rbp, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rbx, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rdx, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rax, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rcx, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rsp, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rip, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.rflags, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.cs, __field
.set __field, __field + 2*(1)
.equ SIGCONTEXT_STRUC.gs, __field
.set __field, __field + 2*(1)
.equ SIGCONTEXT_STRUC.fs, __field
.set __field, __field + 2*(1)
.equ SIGCONTEXT_STRUC.__pad0, __field
.set __field, __field + 2*(1)
.equ SIGCONTEXT_STRUC.err, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.trapno, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.oldmask, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.cr2, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.fpstate, __field
.set __field, __field + 8*(1)
.equ SIGCONTEXT_STRUC.reserved, __field
.set __field, __field + 8*(8)
.equ SIGCONTEXT_STRUC.size, __field-SIGCONTEXT_STRUC.r8
.equ SIGCONTEXT_STRUC_size, (__field-SIGCONTEXT_STRUC)

.section .text
.set __field, 0
.equ SIGNALSTACK_STRUC, __field
.equ SIGNALSTACK_STRUC.ss_sp, __field
.set __field, __field + 8*(1)
.equ SIGNALSTACK_STRUC.ss_flags, __field
.set __field, __field + 8*(1)
.equ SIGNALSTACK_STRUC.ss_size, __field
.set __field, __field + 8*(1)
.equ SIGNALSTACK_STRUC.size, __field-SIGNALSTACK_STRUC.ss_sp
.equ SIGNALSTACK_STRUC_size, (__field-SIGNALSTACK_STRUC)

.section .text
.set __field, 0
.equ SIGSET_T_STRUC, __field
.equ SIGSET_T_STRUC.sig, __field
.set __field, __field + 8*(64 / 8)
.equ SIGSET_T_STRUC.size, __field-SIGSET_T_STRUC.sig
.equ SIGSET_T_STRUC_size, (__field-SIGSET_T_STRUC)

.section .text
.set __field, 0
.equ UCONTEXT_STRUC, __field
.equ UCONTEXT_STRUC.uc_flags, __field
.set __field, __field + 8*(1)
.equ UCONTEXT_STRUC.uc_link, __field
.set __field, __field + 8*(1)
.equ UCONTEXT_STRUC.uc_stack, __field
.set __field, __field + 1*(SIGNALSTACK_STRUC.size)
.equ UCONTEXT_STRUC.uc_mcontext, __field
.set __field, __field + 1*(SIGCONTEXT_STRUC.size)
.equ UCONTEXT_STRUC.uc_sigmask, __field
.set __field, __field + 1*(SIGSET_T_STRUC.size)
.equ UCONTEXT_STRUC_size, (__field-UCONTEXT_STRUC)

.section .text

.section .rodata
__base.rodata:
msgDivisionByZero:
    .ascii "Division by zero error"
    .byte 10
.equ msgDivisionByZero.len, .-msgDivisionByZero
msgSignalError:
    .ascii "sigaction error, terminating program."
    .byte 10
.equ msgSignalError.len, .-msgSignalError

.section .data
__base.data:
sigaction:
__macro23_strucstart:
.if ((SIGACTION_STRUC.sa_handler-SIGACTION_STRUC)-(.-__macro23_strucstart))
    .zero ((SIGACTION_STRUC.sa_handler-SIGACTION_STRUC)-(.-__macro23_strucstart))
.endif
    .quad 0
.if ((SIGACTION_STRUC.sa_flags-SIGACTION_STRUC)-(.-__macro23_strucstart))
    .zero ((SIGACTION_STRUC.sa_flags-SIGACTION_STRUC)-(.-__macro23_strucstart))
.endif
    .quad 0
.if ((SIGACTION_STRUC.sa_restorer-SIGACTION_STRUC)-(.-__macro23_strucstart))
    .zero ((SIGACTION_STRUC.sa_restorer-SIGACTION_STRUC)-(.-__macro23_strucstart))
.endif
    .quad 0
.if ((SIGACTION_STRUC.sa_mask-SIGACTION_STRUC)-(.-__macro23_strucstart))
    .zero ((SIGACTION_STRUC.sa_mask-SIGACTION_STRUC)-(.-__macro23_strucstart))
.endif
.if (128)
    .zero (128)
.endif
.if (SIGACTION_STRUC_size-(.-__macro23_strucstart))
    .zero (SIGACTION_STRUC_size-(.-__macro23_strucstart))
.endif

.section .text
__base.txt:
.global _start
_start:
    mov rax, OFFSET FLAT:sigFPEHandler
    mov qword ptr [sigaction+SIGACTION_STRUC.sa_handler],rax
    mov rax,0x04000000 | 0x00000004
    mov qword ptr [sigaction+SIGACTION_STRUC.sa_flags],rax
    mov rax, OFFSET FLAT:_start.exit
    mov qword ptr [sigaction+SIGACTION_STRUC.sa_restorer],rax
    mov r10,64 / 8
    xor rdx, rdx
    mov rsi, OFFSET FLAT:sigaction
    mov edi, 8
    mov eax, 13
    syscall
    and rax,rax
    js _start.error
    mov rcx,10
_start.repeat:
    mov rax,rcx
_start.oper:
    idiv rax
    dec rcx
    and rcx,rcx
    jge _start.repeat
_start.done:
    jmp _start.exit
_start.error:
    mov rdx, OFFSET FLAT:msgSignalError.len
    mov rsi, OFFSET FLAT:msgSignalError
    mov edi, 1
    mov eax, 1
    syscall
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
sigFPEHandler:
    mov rax,[rdx+UCONTEXT_STRUC.uc_mcontext+SIGCONTEXT_STRUC.rip]
    mov rdx, OFFSET FLAT:msgDivisionByZero.len
    mov rsi, OFFSET FLAT:msgDivisionByZero
    mov edi, 2
    mov eax, 1
    syscall
    ret

# Test-only BIO fault injection. Real TLS and HTTP remain in fetch-ticker.s.
.section .rodata
.L_mode: .asciz "FETCH_TEST_IO"
.L_write: .asciz "BIO_write"
.L_read: .asciz "BIO_read"
.section .bss
.align 8
.L_write_retry: .quad 0
.L_read_retry: .quad 0
.section .text
.globl BIO_write
.type BIO_write,@function
BIO_write:
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %r12
    movq %rsi, %r13
    movl %edx, %r14d
    call BIO_method_type@PLT
    cmpl $519, %eax
    jne .L_real_write
    leaq .L_mode(%rip), %rdi
    call getenv@PLT
    testq %rax, %rax
    jz .L_real_write
    cmpb $'p', (%rax)
    jne .L_real_write
    cmpq $0, .L_write_retry(%rip)
    jne .L_partial
    movq $1, .L_write_retry(%rip)
    movq %r12, %rdi
    movl $8, %esi
    call BIO_set_flags@PLT
    movl $-1, %eax
    jmp .L_io_return
.L_partial:
    cmpl $7, %r14d
    jbe .L_real_write
    movl $7, %r14d
.L_real_write:
    movq $-1, %rdi
    leaq .L_write(%rip), %rsi
    call dlsym@PLT
    movq %r12, %rdi
    movq %r13, %rsi
    movl %r14d, %edx
    call *%rax
.L_io_return:
    popq %r14
    popq %r13
    popq %r12
    ret
.globl BIO_read
.type BIO_read,@function
BIO_read:
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %r12
    movq %rsi, %r13
    movl %edx, %r14d
    call BIO_method_type@PLT
    cmpl $519, %eax
    jne .L_inner_read
    leaq .L_mode(%rip), %rdi
    call getenv@PLT
    testq %rax, %rax
    jz .L_real_read
    cmpb $'f', (%rax)
    je .L_fatal_read
    cmpb $'p', (%rax)
    jne .L_real_read
    cmpq $0, .L_read_retry(%rip)
    jne .L_real_read
    movq $1, .L_read_retry(%rip)
    movq %r12, %rdi
    movl $8, %esi
    call BIO_set_flags@PLT
    movl $-1, %eax
    jmp .L_io_return
.L_fatal_read:
    cmpq $0, .L_read_retry(%rip)
    je .L_real_read
    movq %r12, %rdi
    movl $15, %esi
    call BIO_clear_flags@PLT
    movl $-1, %eax
    jmp .L_io_return
# Socket/filter BIO calls inside OpenSSL must neither inject faults nor mark
# the application's read as complete (handshake I/O also passes through here).
.L_inner_read:
    movq $-1, %rdi
    leaq .L_read(%rip), %rsi
    call dlsym@PLT
    movq %r12, %rdi
    movq %r13, %rsi
    movl %r14d, %edx
    call *%rax
    jmp .L_io_return
.L_real_read:
    movq $-1, %rdi
    leaq .L_read(%rip), %rsi
    call dlsym@PLT
    movq %r12, %rdi
    movq %r13, %rsi
    movl %r14d, %edx
    call *%rax
    testl %eax, %eax
    jle .L_io_return
    movq $1, .L_read_retry(%rip)
    jmp .L_io_return
.section .note.GNU-stack,"",@progbits
.section .text
.globl fsync
.type fsync,@function
fsync:
    pushq %r12
    movl %edi, %r12d
    leaq .L_mode(%rip), %rdi
    call getenv@PLT
    testq %rax, %rax
    jz .L_fsync_real
    cmpb $'s', (%rax)
    jne .L_fsync_real
    movl $-1, %eax
    popq %r12
    ret
.L_fsync_real:
    movl $74, %eax
    movl %r12d, %edi
    syscall
    popq %r12
    ret
.globl rename
.type rename,@function
rename:
    pushq %r12
    pushq %r13
    subq $8, %rsp
    movq %rdi, %r12
    movq %rsi, %r13
    leaq .L_mode(%rip), %rdi
    call getenv@PLT
    testq %rax, %rax
    jz .L_rename_real
    cmpb $'r', (%rax)
    jne .L_rename_real
    movl $-1, %eax
    jmp .L_rename_ret
.L_rename_real:
    movl $82, %eax
    movq %r12, %rdi
    movq %r13, %rsi
    syscall
.L_rename_ret:
    addq $8, %rsp
    popq %r13
    popq %r12
    ret
.section .note.GNU-stack,"",@progbits

# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Partition a million floats among POSIX threads and time the sum.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    _SC_NPROCESSORS_ONLN, 84
    .equ    TOTAL_SIZE, 1000000
    .equ    FLOAT_SIZE, 4
    .equ    MAX_THREADS, 128
    .equ    SYS_mmap, 9
    .equ    SYS_clock_gettime, 228
    .equ    CLOCK_MONOTONIC, 1
    .equ    PROT_RW, 3
    .equ    PRIVATE_ANON, 0x22

    .section .rodata
fmt_cores:
    .asciz "CPUs detected: %ld. Spawning %ld threads.\n"
fmt_stats:
    .asciz "Workload: %ld per thread (Last: %ld). Total: %ld floats.\n"
fmt_verify:
    .asciz "Verification:\n  First element: %.2f\n  Last element:  %.2f\n"
fmt_done:
    .asciz "Multi-threaded AVX2 processing complete.\n"
fmt_time:
    .asciz "Execution Time: %ld.%09ld seconds\n"

    .section .bss
    .balign 16
t_start:
    .skip   16
t_end:
    .skip   16
thread_ids:
    .skip   8*MAX_THREADS
thread_args:
    .skip   32*MAX_THREADS
array_a_ptr:
    .skip   8
array_b_ptr:
    .skip   8
result_ptr:
    .skip   8

    .section .text
    .global _start
    .type   _start, @function
_start:

    # 1. Memory Allocation (mmap)
    movq    $TOTAL_SIZE, %r15
    imulq   $FLOAT_SIZE, %r15
    movq    $3, %r14
    leaq    array_a_ptr(%rip), %r12
.alloc_loop:
    movq    $SYS_mmap, %rax
    xorq    %rdi, %rdi
    movq    %r15, %rsi
    movq    $PROT_RW, %rdx                    # PROT_READ | PROT_WRITE
    movq    $PRIVATE_ANON, %r10                 # MAP_PRIVATE | MAP_ANONYMOUS
    movq    $-1, %r8
    xorq    %r9, %r9
    syscall
    testq   %rax, %rax
    js      .Lbad
    movq    %rax, (%r12)
    addq    $8, %r12
    decq    %r14
    jnz     .alloc_loop

    # 2. Data Initialization
    movq    array_a_ptr(%rip), %rdi
    movq    $TOTAL_SIZE, %rsi
    movl    $0x3fc00000, %eax           # 1.5f
    vmovd   %eax, %xmm0
    call    generate_data@PLT
    movq    array_b_ptr(%rip), %rdi
    movq    $TOTAL_SIZE, %rsi
    movl    $0x40200000, %eax           # 2.5f
    vmovd   %eax, %xmm0
    call    generate_data@PLT

    # 3. System Discovery
    movq    $_SC_NPROCESSORS_ONLN, %rdi
    call    sysconf@PLT
    testq   %rax, %rax
    jle     .Lbad
    movq    %rax, %r12                  # Core count
    shrq    $1, %rax                    # Threads = Cores/2
    jnz     .set_threads
    movq    $1, %rax
.set_threads:
    movq    %rax, %r13                  # Thread count
    movl    $MAX_THREADS, %ecx
    cmpq    %rcx, %r13
    cmovaq  %rcx, %r13

    # 4. Work Distribution Info
    xorq    %rdx, %rdx
    movq    $TOTAL_SIZE, %rax
    divq    %r13
    movq    %rax, %r14                  # Q
    movq    %rdx, %r15                  # R
    leaq    fmt_cores(%rip), %rdi
    movq    %r12, %rsi
    movq    %r13, %rdx
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    leaq    fmt_stats(%rip), %rdi
    movq    %r14, %rsi
    movq    %r14, %rdx
    addq    %r15, %rdx                  # Print Q + R for last thread
    movq    $TOTAL_SIZE, %rcx
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad

    # START TIMER
    movq    $SYS_clock_gettime, %rax
    movq    $CLOCK_MONOTONIC, %rdi
    leaq    t_start(%rip), %rsi
    syscall
    testq   %rax, %rax
    js      .Lbad

    # 5. Thread Spawning
    xorq    %rbx, %rbx
spawn_loop:
    cmpq    %r13, %rbx
    je      wait_loop
    movq    %rbx, %rax
    shlq    $5, %rax                    # Struct size 32
    leaq    thread_args(%rip), %rcx
    addq    %rax, %rcx
    movq    %rbx, %rax
    imulq   %r14, %rax
    shlq    $2, %rax                    # Float offset in bytes
    movq    result_ptr(%rip), %r8
    addq    %rax, %r8
    movq    %r8, 0(%rcx)
    movq    array_a_ptr(%rip), %r8
    addq    %rax, %r8
    movq    %r8, 8(%rcx)
    movq    array_b_ptr(%rip), %r8
    addq    %rax, %r8
    movq    %r8, 16(%rcx)
    movq    %r14, %r8                   # count = Q
    movq    %r13, %r9
    decq    %r9
    cmpq    %r9, %rbx
    jne     .launch
    addq    %r15, %r8                   # Last thread gets Q + R
.launch:
    movq    %r8, 24(%rcx)
    leaq    thread_ids(%rip), %rdi
    leaq    (%rdi, %rbx, 8), %rdi
    xorq    %rsi, %rsi
    leaq    avx2_thread_bridge(%rip), %rdx
    call    pthread_create@PLT
    testl   %eax, %eax
    jnz     .Lbad
    incq    %rbx
    jmp     spawn_loop
wait_loop:
    xorq    %rbx, %rbx
join_it:
    cmpq    %r13, %rbx
    je      finish_timing
    leaq    thread_ids(%rip), %rax
    movq    (%rax, %rbx, 8), %rdi
    xorq    %rsi, %rsi
    call    pthread_join@PLT
    testl   %eax, %eax
    jnz     .Lbad
    incq    %rbx
    jmp     join_it
finish_timing:

    # END TIMER
    movq    $SYS_clock_gettime, %rax
    movq    $CLOCK_MONOTONIC, %rdi
    leaq    t_end(%rip), %rsi
    syscall
    testq   %rax, %rax
    js      .Lbad

    # Calculate Time Delta
    movq    t_end(%rip), %rsi
    subq    t_start(%rip), %rsi         # Seconds
    movq    t_end+8(%rip), %rdx
    subq    t_start+8(%rip), %rdx       # Nanoseconds
    jns     .print_time
    decq    %rsi                        # Borrow sec
    addq    $1000000000, %rdx           # Add 1s worth of nsec
.print_time:
    leaq    fmt_time(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
verify_step:
    # Validate all lanes before printing the historical endpoint sample.
    movq    result_ptr(%rip), %rdi
    movl    $TOTAL_SIZE, %ecx
    movl    $0x40800000, %eax           # Exactly 4.0f
    repe scasl
    jne     .Lbad

    # First element
    movq    result_ptr(%rip), %rax
    vmovss  (%rax), %xmm0
    vcvtss2sd %xmm0, %xmm0, %xmm0

    # Last element
    movq    result_ptr(%rip), %rbx
    movq    $TOTAL_SIZE, %rcx
    decq    %rcx
    shlq    $2, %rcx
    vmovss  (%rbx, %rcx), %xmm1
    vcvtss2sd %xmm1, %xmm1, %xmm1
    leaq    fmt_verify(%rip), %rdi
    movb    $2, %al
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
finish:
    leaq    fmt_done(%rip), %rdi
    xorl    %eax, %eax
    call    printf@PLT
    testl   %eax, %eax
    js      .Lbad
    xorl    %edi, %edi
    call    fflush@PLT
    testl   %eax, %eax
    jnz     .Lbad
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    call    exit@PLT                    # Release all mappings and remaining threads
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits

# ==============================================================================
# Project:     CUDA Complex Quadratic Solver Host Orchestrator
# File:         complex_quad_solver_host.s
# Author:      agguro
# Date:        August 20, 2026 
# Description: x86_64 host orchestrator for complex quadratic equation solver.
#              Safe RBP-based Argument Parsing & Full CUDA Driver Initialization.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
#
# Copyright 2026 agguro
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#        http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# ==============================================================================

.equ DOUBLE_SIZE,        8    
.equ PADDED_COEFFS,      8    
.equ OUTPUT_ROOTS,       4    
.equ SIZEOF_INPUT_ROW,   (PADDED_COEFFS * DOUBLE_SIZE)   # 64 Bytes
.equ SIZEOF_OUTPUT_ROW,  (PADDED_COEFFS * DOUBLE_SIZE)   # 64 Bytes
.equ MAX_ROWS,           4194304                         # Max rows supported
.equ HOST_IN_BUF_SIZE,   (MAX_ROWS * SIZEOF_INPUT_ROW)  
.equ HOST_OUT_BUF_SIZE,  (MAX_ROWS * SIZEOF_OUTPUT_ROW) 

.equ SYS_OPEN,    2
.equ SYS_CLOSE,   3
.equ SYS_MMAP,    9
.equ SYS_MUNMAP,  11
.equ SYS_EXIT,    231
.equ O_RDONLY,    0
.equ PROT_READ,   1
.equ MAP_PRIVATE, 2

.section .rodata
    .align 16
    kernel_bin:    .incbin "complex_quadratic_solver.cubin"
    kernel_name:   .asciz  "complex_quadratic_solver"
    usage_msg:     .asciz  "Usage: %s <input.csv> [-o <output.csv>]\n"
    opt_o:         .asciz  "-o"
    csv_format:    .asciz  "%lf,%lf,%lf,%lf,%lf,%lf"
    csv_row_fmt:   .asciz  "%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f\n"
    res_fmt:       .asciz  "Row %ld: Roots -> R1: (%+.4f, %+.4fi) | R2: (%+.4f, %+.4fi)\n"
    hdr_msg:       .asciz  "\n--- GPU Execution Results (Double Precision) ---\n"

.section .data
    .align 16
    d_in_ptr:      .quad 0
    d_out_ptr:     .quad 0
    h_module:      .quad 0
    h_func:        .quad 0
    out_fd:        .quad 1                                       
    k_params:      .quad kparam_in_ptr, kparam_out_ptr, kparam_N
    kparam_in_ptr: .quad 0
    kparam_out_ptr:.quad 0
    kparam_N:      .long 0
    .align 8

.section .text
.globl _start
_start:
    # --- 1. Argument Parsing ---
    # Stack layout at _start: (%rsp) = argc, 8(%rsp) = argv[0], 16(%rsp) = argv[1]...
    movq    (%rsp), %r15                    # %r15 = argc
    movq    8(%rsp), %r11                   # %r11 = argv[0] (program name)
    cmpq    $2, %r15
    jl      .L_usage

    movq    16(%rsp), %r12                  # %r12 = input filename (argv[1])
    
    # Check for additional arguments like "-o <file>"
    movq    $2, %rbx                        # argv index = 2
.L_arg_loop:
    cmpq    %r15, %rbx
    jge     .L_arg_done
    movq    8(%rsp, %rbx, 8), %rdi          # argv[rbx]
    leaq    opt_o(%rip), %rsi
    call    strcmp_local
    testl   %eax, %eax
    jnz     .L_arg_next

    # Found -o, check next argument
    incq    %rbx
    cmpq    %r15, %rbx
    jge     .L_usage
    movq    8(%rsp, %rbx, 8), %rdi          # argv[rbx] (output file path)
    movq    $577, %rsi                      # O_CREAT | O_WRONLY | O_TRUNC (0x241 = 577)
    movq    $438, %rdx                      # 0666 permissions
    movq    $SYS_OPEN, %rax
    syscall
    testq   %rax, %rax
    js      .L_usage
    movq    %rax, out_fd(%rip)
.L_arg_next:
    incq    %rbx
    jmp     .L_arg_loop

.L_usage:
    leaq    usage_msg(%rip), %rdi
    movq    %r11, %rsi
    xorl    %eax, %eax
    call    printf@PLT
    movl    $1, %edi
    jmp     .L_exit

.L_arg_done:
    pushq   %rbp
    movq    %rsp, %rbp
    andq    $-16, %rsp
    subq    $256, %rsp                      # Scratch space

    # --- 2. CUDA Setup ---
    xorl    %edi, %edi
    call    cuInit@PLT
    leaq    128(%rsp), %rdi
    xorl    %esi, %esi
    call    cuDeviceGet@PLT
    leaq    136(%rsp), %rdi
    xorl    %esi, %esi
    movl    128(%rsp), %edx
    call    cuCtxCreate_v2@PLT
    leaq    h_module(%rip), %rdi
    leaq    kernel_bin(%rip), %rsi
    call    cuModuleLoadData@PLT
    leaq    h_func(%rip), %rdi
    movq    h_module(%rip), %rsi
    leaq    kernel_name(%rip), %rdx
    call    cuModuleGetFunction@PLT

    # --- 3. Input File Mapping ---
    movq    %r12, %rdi
    movq    $O_RDONLY, %rsi
    xorq    %rdx, %rdx
    movq    $SYS_OPEN, %rax
    syscall
    testq   %rax, %rax
    js      .L_usage
    movq    %rax, %r12                      # %r12 = input file fd

    subq    $144, %rsp
    movq    %r12, %rdi
    movq    %rsp, %rsi
    movq    $5, %rax                        # sys_fstat
    syscall
    movq    48(%rsp), %r8                   # File size
    addq    $144, %rsp

    xorq    %rdi, %rdi
    movq    %r8, %rsi                       # File length
    movq    $PROT_READ, %rdx
    movq    $MAP_PRIVATE, %r10
    movq    %r12, %r8
    xorq    %r9, %r9
    movq    $SYS_MMAP, %rax
    syscall
    movq    %rax, %r15                      # %r15 = mapped memory address

    # Allocate Host Buffers
    movq    $HOST_IN_BUF_SIZE, %rdi
    call    malloc@PLT
    movq    %rax, %r13                      # %r13 = Host input buffer

    movq    $HOST_OUT_BUF_SIZE, %rdi
    call    malloc@PLT
    movq    %rax, %r14                      # %r14 = Host output buffer

    # --- 4. CSV Parsing ---
    movq    %r15, %r12                      # Text scan pointer
    xorq    %rbx, %rbx                      # Row counter = 0

.Lscan_loop:
    cmpq    $MAX_ROWS, %rbx
    jge     .Lscan_done
    
    # Check EOF
    movb    (%r12), %al
    testb   %al, %al
    jz      .Lscan_done

    movq    %rbx, %rax
    imulq   $SIZEOF_INPUT_ROW, %rax
    addq    %r13, %rax                      # Target address in host input buffer

    movq    %r12, %rdi
    leaq    csv_format(%rip), %rsi
    movq    %rax, %rdx
    leaq    8(%rax), %rcx
    leaq    16(%rax), %r8
    leaq    24(%rax), %r9

    subq    $16, %rsp
    leaq    32(%rax), %r10
    movq    %r10, 0(%rsp)
    leaq    40(%rax), %r10
    movq    %r10, 8(%rsp)
    xorl    %eax, %eax
    call    sscanf@PLT
    addq    $16, %rsp

    cmpq    $6, %rax
    jne     .L_skip_to_nl
    incq    %rbx

.L_skip_to_nl:
    movb    (%r12), %al
    testb   %al, %al
    jz      .Lscan_done
    incq    %r12
    cmpb    $10, %al                        # '\n'
    je      .Lscan_loop
    jmp     .L_skip_to_nl

.Lscan_done:
    testq   %rbx, %rbx
    jz      .L_cleanup                      # No valid rows

    # --- 5. GPU Execution ---
    leaq    d_in_ptr(%rip), %rdi
    movq    %rbx, %rsi
    imulq   $SIZEOF_INPUT_ROW, %rsi
    call    cuMemAlloc_v2@PLT

    leaq    d_out_ptr(%rip), %rdi
    movq    %rbx, %rsi
    imulq   $SIZEOF_OUTPUT_ROW, %rsi
    call    cuMemAlloc_v2@PLT

    # Host -> Device
    movq    d_in_ptr(%rip), %rdi
    movq    %r13, %rsi
    movq    %rbx, %rdx
    imulq   $SIZEOF_INPUT_ROW, %rdx
    call    cuMemcpyHtoD_v2@PLT

    # Setup Kernel Parameters
    movq    d_in_ptr(%rip), %rax
    movq    %rax, kparam_in_ptr(%rip)
    movq    d_out_ptr(%rip), %rax
    movq    %rax, kparam_out_ptr(%rip)
    movl    %ebx, kparam_N(%rip)

    # Grid & Block calculation: Block = 256, Grid = (N + 255) / 256
    movq    %rbx, %rax
    addq    $255, %rax
    shrq    $8, %rax                        # %rax = gridDimX

    movq    h_func(%rip), %rdi              # Function handle
    movl    %eax, %esi                      # gridDimX
    movl    $1, %edx                        # gridDimY = 1
    movl    $1, %ecx                        # gridDimZ = 1
    movl    $256, %r8d                      # blockDimX = 256
    movl    $1, %r9d                        # blockDimY = 1

    subq    $48, %rsp
    movq    $1, 0(%rsp)                     # blockDimZ = 1
    movq    $0, 8(%rsp)                     # sharedMemBytes = 0
    movq    $0, 16(%rsp)                    # hStream = NULL
    leaq    k_params(%rip), %rax
    movq    %rax, 24(%rsp)                  # kernelParams
    movq    $0, 32(%rsp)                    # extra = NULL
    movq    $0, 40(%rsp)                    # Alignment padding

    call    cuLaunchKernel@PLT
    addq    $48, %rsp

    call    cuCtxSynchronize@PLT

    # Device -> Host
    movq    %r14, %rdi
    movq    d_out_ptr(%rip), %rsi
    movq    %rbx, %rdx
    imulq   $SIZEOF_OUTPUT_ROW, %rdx
    call    cuMemcpyDtoH_v2@PLT

    # --- 6. Printing Results ---
    movq    out_fd(%rip), %r15
    cmpq    $1, %r15
    jne     .L_print_prep
    leaq    hdr_msg(%rip), %rdi
    call    printf@PLT

.L_print_prep:
    xorq    %r12, %r12                      # Current row index = 0
.L_print_loop:
    cmpq    %rbx, %r12
    jge     .L_cleanup

    movq    %r12, %rax
    imulq   $SIZEOF_INPUT_ROW, %rax
    addq    %r13, %rax
    movq    %rax, %rcx                      # Input row ptr

    movq    %r12, %rax
    imulq   $SIZEOF_OUTPUT_ROW, %rax
    addq    %r14, %rax
    movq    %rax, %rdx                      # Output row ptr

    cmpq    $1, %r15
    je      .L_print_terminal

    # Print to CSV file: a1,a2,b1,b2,c1,c2,r1_re,r1_im,r2_re,r2_im
    movsd   0(%rcx), %xmm0
    movsd   8(%rcx), %xmm1
    movsd   16(%rcx), %xmm2
    movsd   24(%rcx), %xmm3
    movsd   32(%rcx), %xmm4
    movsd   40(%rcx), %xmm5
    movsd   0(%rdx), %xmm6
    movsd   8(%rdx), %xmm7
    movsd   16(%rdx), %xmm8
    movsd   24(%rdx), %xmm9

    subq    $32, %rsp
    movsd   %xmm8, 0(%rsp)
    movsd   %xmm9, 8(%rsp)
    movq    %r15, %rdi
    leaq    csv_row_fmt(%rip), %rsi
    movl    $10, %eax
    call    dprintf@PLT
    addq    $32, %rsp
    jmp     .L_loop_inc

.L_print_terminal:
    leaq    res_fmt(%rip), %rdi
    movq    %r12, %rsi
    movsd   0(%rdx), %xmm0
    movsd   8(%rdx), %xmm1
    movsd   16(%rdx), %xmm2
    movsd   24(%rdx), %xmm3
    movl    $4, %eax
    call    printf@PLT

.L_loop_inc:
    incq    %r12
    jmp     .L_print_loop

.L_cleanup:
    movq    out_fd(%rip), %rdi
    cmpq    $1, %rdi
    je      .L_exit_clean
    movq    $SYS_CLOSE, %rax
    syscall

.L_exit_clean:
    movq    %rbp, %rsp
    popq    %rbp
    xorl    %edi, %edi
.L_exit:
    movq    $SYS_EXIT, %rax
    syscall

strcmp_local:
    xorl    %eax, %eax
.L_sloop:
    movb    (%rdi), %dl
    movb    (%rsi), %cl
    cmpb    %cl, %dl
    jne     .L_sdiff
    testb   %dl, %dl
    jz      .L_sdone
    incq    %rdi
    incq    %rsi
    jmp     .L_sloop
.L_sdiff:
    sbbl    %eax, %eax
    orl     $1, %eax
.L_sdone:
    ret

.size _start, . - _start
.section .note.GNU-stack,"",@progbits

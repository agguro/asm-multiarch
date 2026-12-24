# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Partition a million floats among POSIX threads and time the sum.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
    .equ    MAX_THREADS, 128
    .section .rodata
fmt_cores:
    .asciz "CPUs detected: %ld. Spawning %ld threads.\n"
fmt_stats:
    .asciz "Workload: %ld per thread (Last: %ld). Total: %ld floats.\n"
fmt_verify:
    .asciz "Verification:\n  First element: %.2f\n  Last element:  %.2f\n"
fmt_done:
    .asciz "Multi-threaded RVV processing complete.\n"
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
arrays:
    .skip   24

    .equ    TOTAL_SIZE, 1000000
    .equ    SC_ONLINE, 84
    .equ    SYS_MMAP, 222
    .equ    SYS_CLOCK_GETTIME, 113
    .equ    CLOCK_MONOTONIC, 1
    .equ    PROT_RW, 3
    .equ    PRIVATE_ANON, 0x22
    .equ    AT_HWCAP, 16

    .section .text
    .p2align 2
# Enter from the Linux loader. The process owns the three private arrays
# until exit. A failure during spawning must terminate every live worker.
    .global _start
    .type   _start, @function
_start:
    li      a0, AT_HWCAP
    call    getauxval
    li      t6, 0x200028             # V, F and D
    and     a0, a0, t6
    bne     a0, t6, .Lunsupported

    li      s1, TOTAL_SIZE
    lla     s2, arrays
    li      s3, 3
.Lmap:
    li      a0, 0
    slli    a1, s1, 2
    li      a2, PROT_RW
    li      a3, PRIVATE_ANON
    li      a4, -1
    li      a5, 0
    li      a7, SYS_MMAP
    ecall
    bltz    a0, .Lbad
    sd      a0, 0(s2)
    addi    s2, s2, 8
    addi    s3, s3, -1
    bne     s3, zero, .Lmap
    lla     t0, arrays
    ld      s2, 0(t0)
    ld      s3, 8(t0)
    ld      s4, 16(t0)
    mv      a0, s2
    mv      a1, s1
    li      t0, 0x3fc00000
    fmv.w.x fa0, t0
    call    generate_data
    mv      a0, s3
    mv      a1, s1
    li      t0, 0x40200000
    fmv.w.x fa0, t0
    call    generate_data

# Reserve one thread per pair of CPUs, bounded by the static tables.
# Keep quotient and length of the final slice across libc calls.
    .ifdef  uneven
    li      a0, 6                   # Test three slices with one extra float
    .else
    li      a0, SC_ONLINE
    call    sysconf
    .endif
    ble     a0, zero, .Lbad
    mv      a1, a0
    srli    s5, a0, 1
    bnez    s5, 1f
    li      s5, 1
1:
    li      t0, MAX_THREADS
    bleu    s5, t0, 2f
    mv      s5, t0
2:
    divu    s6, s1, s5
    remu    s7, s1, s5
    add     s7, s7, s6
    mv      a2, s5
    lla     a0, fmt_cores
    call    printf
    bltz    a0, .Lbad
    lla     a0, fmt_stats
    mv      a1, s6
    mv      a2, s7
    mv      a3, s1
    call    printf
    bltz    a0, .Lbad

    li      a0, CLOCK_MONOTONIC
    lla     a1, t_start
    li      a7, SYS_CLOCK_GETTIME
    ecall
    bnez    a0, .Lbad
    li      s8, 0
    lla     s9, thread_ids
    lla     s10, thread_args
.Lspawn:
    mul     t0, s8, s6
    slli    t0, t0, 2
    add     t1, s4, t0
    add     t2, s2, t0
    add     t3, s3, t0
    slli    a0, s8, 3
    add     a0, s9, a0
    li      a1, 0
    lla     a2, avx2_thread_bridge
    slli    a3, s8, 5
    add     a3, s10, a3
    addi    s8, s8, 1
    mv      t4, s6
    bne     s8, s5, 3f
    mv      t4, s7
3:
    sd      t1, 0(a3)
    sd      t2, 8(a3)
    sd      t3, 16(a3)
    sd      t4, 24(a3)
    call    pthread_create
    bnez    a0, .Lbad
    bltu    s8, s5, .Lspawn

    li      s8, 0
.Ljoin:
    slli    t0, s8, 3
    add     t0, t0, s9
    ld      a0, 0(t0)
    li      a1, 0
    call    pthread_join
    bnez    a0, .Lbad
    addi    s8, s8, 1
    bltu    s8, s5, .Ljoin
    li      a0, CLOCK_MONOTONIC
    lla     a1, t_end
    li      a7, SYS_CLOCK_GETTIME
    ecall
    bnez    a0, .Lbad

# Borrow one second when the fractional part crosses a second boundary.
    lla     t0, t_start
    ld      t1, 0(t0)
    ld      t2, 8(t0)
    ld      a1, 16(t0)
    ld      a2, 24(t0)
    sub     a1, a1, t1
    sub     a2, a2, t2
    bge     a2, zero, .Ltime
    addi    a1, a1, -1
    li      t0, 1000000000
    add     a2, a2, t0
.Ltime:
    lla     a0, fmt_time
    call    printf
    bltz    a0, .Lbad
    mv      t0, s4
    li      t1, 0x40800000          # Exactly 4.0f
.Lverify:
    lw      t2, 0(t0)
    addi    t0, t0, 4
    bne     t2, t1, .Lbad
    addi    s1, s1, -1
    bne     s1, zero, .Lverify
    flw     ft0, 0(s4)
    flw     ft1, -4(t0)
    fcvt.d.s ft0, ft0
    fcvt.d.s ft1, ft1
    fmv.x.d a1, ft0
    fmv.x.d a2, ft1
    lla     a0, fmt_verify
    call    printf
    bltz    a0, .Lbad
    lla     a0, fmt_done
    call    printf
    bltz    a0, .Lbad
    li      a0, 0
    call    fflush
    bnez    a0, .Lbad
    call    exit
.Lunsupported:
    li      a0, 77
    call    exit
.Lbad:
    li      a0, 1
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits

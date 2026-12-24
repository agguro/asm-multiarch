// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Partition a million floats among POSIX threads and time the sum.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
    .equ    MAX_THREADS, 128
    .section .rodata
fmt_cores:
    .asciz "CPUs detected: %ld. Spawning %ld threads.\n"
fmt_stats:
    .asciz "Workload: %ld per thread (Last: %ld). Total: %ld floats.\n"
fmt_verify:
    .asciz "Verification:\n  First element: %.2f\n  Last element:  %.2f\n"
fmt_done:
    .asciz "Multi-threaded NEON processing complete.\n"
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
// Enter from the Linux loader. The process owns the three private arrays
// until exit. A failure during spawning must terminate every live worker.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #AT_HWCAP
    bl      getauxval
    and     w0, w0, #3              // FP and ASIMD
    cmp     w0, #3
    b.ne    .Lunsupported

    ldr     x19, =TOTAL_SIZE
    adr     x20, arrays
    mov     x21, #3
.Lmap:
    mov     x0, #0
    lsl     x1, x19, #2
    mov     x2, #PROT_RW
    mov     x3, #PRIVATE_ANON
    mov     x4, #-1
    mov     x5, #0
    mov     x8, #SYS_MMAP
    svc     #0
    tbnz    x0, #63, .Lbad
    str     x0, [x20], #8
    subs    x21, x21, #1
    b.ne    .Lmap
    adr     x9, arrays
    ldp     x20, x21, [x9]
    ldr     x22, [x9, #16]
    mov     x0, x20
    mov     x1, x19
    fmov    s0, #1.5
    bl      generate_data
    mov     x0, x21
    mov     x1, x19
    fmov    s0, #2.5
    bl      generate_data

// Reserve one thread per pair of CPUs, bounded by the static tables.
// Keep quotient and length of the final slice across libc calls.
    .ifdef  uneven
    mov     x0, #6                  // Test three slices with one extra float
    .else
    mov     w0, #SC_ONLINE
    bl      sysconf
    .endif
    cmp     x0, #0
    b.le    .Lbad
    mov     x1, x0
    lsr     x23, x0, #1
    cmp     x23, #0
    csinc   x23, x23, xzr, ne
    mov     x9, #MAX_THREADS
    cmp     x23, x9
    csel    x23, x23, x9, ls
    udiv    x24, x19, x23
    msub    x25, x24, x23, x19
    add     x25, x25, x24
    mov     x2, x23
    adr     x0, fmt_cores
    bl      printf
    tbnz    w0, #31, .Lbad
    adr     x0, fmt_stats
    mov     x1, x24
    mov     x2, x25
    mov     x3, x19
    bl      printf
    tbnz    w0, #31, .Lbad

    mov     x0, #CLOCK_MONOTONIC
    adr     x1, t_start
    mov     x8, #SYS_CLOCK_GETTIME
    svc     #0
    cbnz    x0, .Lbad
    mov     x26, #0
    adr     x27, thread_ids
    adr     x28, thread_args
.Lspawn:
    mul     x9, x26, x24
    add     x10, x22, x9, lsl #2
    add     x11, x20, x9, lsl #2
    add     x12, x21, x9, lsl #2
    add     x0, x27, x26, lsl #3
    mov     x1, #0
    adr     x2, avx2_thread_bridge
    add     x3, x28, x26, lsl #5
    add     x26, x26, #1
    cmp     x26, x23
    csel    x13, x25, x24, eq
    stp     x10, x11, [x3]
    stp     x12, x13, [x3, #16]
    bl      pthread_create
    cbnz    w0, .Lbad
    cmp     x26, x23
    b.lo    .Lspawn

    mov     x26, #0
.Ljoin:
    ldr     x0, [x27, x26, lsl #3]
    mov     x1, #0
    bl      pthread_join
    cbnz    w0, .Lbad
    add     x26, x26, #1
    cmp     x26, x23
    b.lo    .Ljoin
    mov     x0, #CLOCK_MONOTONIC
    adr     x1, t_end
    mov     x8, #SYS_CLOCK_GETTIME
    svc     #0
    cbnz    x0, .Lbad

// Borrow one second when the fractional part crosses a second boundary.
    adr     x9, t_start
    ldp     x10, x11, [x9]
    ldp     x1, x2, [x9, #16]
    sub     x1, x1, x10
    subs    x2, x2, x11
    b.ge    .Ltime
    sub     x1, x1, #1
    ldr     x9, =1000000000
    add     x2, x2, x9
.Ltime:
    adr     x0, fmt_time
    bl      printf
    tbnz    w0, #31, .Lbad
    mov     x9, x22
    mov     w10, #0x40800000        // Exactly 4.0f
.Lverify:
    ldr     w11, [x9], #4
    cmp     w11, w10
    b.ne    .Lbad
    subs    x19, x19, #1
    b.ne    .Lverify
    ldr     s0, [x22]
    ldur    s1, [x9, #-4]
    fcvt    d0, s0
    fcvt    d1, s1
    adr     x0, fmt_verify
    bl      printf
    tbnz    w0, #31, .Lbad
    adr     x0, fmt_done
    bl      printf
    tbnz    w0, #31, .Lbad
    mov     x0, #0
    bl      fflush
    cbnz    w0, .Lbad
    bl      exit
.Lunsupported:
    mov     w0, #77
    bl      exit
.Lbad:
    mov     w0, #1
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

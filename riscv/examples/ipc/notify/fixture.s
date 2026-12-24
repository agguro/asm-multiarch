# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Trace libnotify arguments and simulate individual failures.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
mode:
    .asciz  "FAIL_AT"
show:
    .asciz  "show"
release:
    .asciz  "unref"
cleanup:
    .asciz  "uninit"
    .section .bss
object:
    .skip   1
    .section .text
    .p2align 2

# Each fixture call traces its arguments with puts. Preserve s1
# and the link across libc calls. Volatile registers may change.
    .macro  begin name
    .global \name
    .type   \name, @function
\name:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    .endm
    .macro  finish name
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   \name, .-\name
    .endm
    .macro  success stage
    lla     a0, mode
    call    getenv
    beqz    a0, .Lbad
    lbu     a0, 0(a0)
    li      t6, \stage
    xor     a0, a0, t6
    snez    a0, a0
    .endm
    .macro  validate
    lla     a2, object
    bne     a0, a2, .Lbad
    .endm

# Application name a0, return gboolean a0.
    begin   notify_init
    call    puts
    success 49
    finish  notify_init

# Summary a0, body a1, null icon a2. Return an opaque handle or NULL.
    begin   notify_notification_new
    bnez    a2, .Lbad
    mv      s1, a1
    call    puts
    mv      a0, s1
    call    puts
    success 50
    beqz    a0, .Lreturn
    lla     a0, object
.Lreturn:
    finish  notify_notification_new

# Object a0 and null error pointer a1, return gboolean a0.
    begin   notify_notification_show
    validate
    bnez    a1, .Lbad
    lla     a0, show
    call    puts
    success 51
    finish  notify_notification_show

# Validate the handle in a0 and trace both void cleanup calls.
    begin   g_object_unref
    validate
    lla     a0, release
    call    puts
    finish  g_object_unref

    begin   notify_uninit
    lla     a0, cleanup
    call    puts
    finish  notify_uninit
.Lbad:
    li      a0, 2
    call    exit

    .section .note.GNU-stack,"",@progbits

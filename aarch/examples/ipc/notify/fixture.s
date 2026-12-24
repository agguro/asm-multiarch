// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Trace libnotify arguments and simulate individual failures.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

// Each fixture call traces its arguments with puts. Preserve x19
// and the link across libc calls. Volatile registers may change.
    .macro  begin name
    .global \name
    .type   \name, %function
\name:
    stp     x19, x30, [sp, #-16]!
    .endm
    .macro  finish name
    ldp     x19, x30, [sp], #16
    ret
    .size   \name, .-\name
    .endm
    .macro  success stage
    adr     x0, mode
    bl      getenv
    cbz     x0, .Lbad
    ldrb    w0, [x0]
    cmp     w0, #\stage
    cset    w0, ne
    .endm
    .macro  validate
    adr     x2, object
    cmp     x0, x2
    b.ne    .Lbad
    .endm

// Application name x0, return gboolean w0.
    begin   notify_init
    bl      puts
    success 49
    finish  notify_init

// Summary x0, body x1, null icon x2. Return an opaque handle or NULL.
    begin   notify_notification_new
    cbnz    x2, .Lbad
    mov     x19, x1
    bl      puts
    mov     x0, x19
    bl      puts
    success 50
    cbz     x0, .Lreturn
    adr     x0, object
.Lreturn:
    finish  notify_notification_new

// Object x0 and null error pointer x1, return gboolean w0.
    begin   notify_notification_show
    validate
    cbnz    x1, .Lbad
    adr     x0, show
    bl      puts
    success 51
    finish  notify_notification_show

// Validate the handle in x0 and trace both void cleanup calls.
    begin   g_object_unref
    validate
    adr     x0, release
    bl      puts
    finish  g_object_unref

    begin   notify_uninit
    adr     x0, cleanup
    bl      puts
    finish  notify_uninit
.Lbad:
    mov     w0, #2
    bl      exit

    .section .note.GNU-stack,"",%progbits

// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Select an acknowledged byte stream or a command pipeline.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../pipe.inc"
    .ifdef  pipeline
    .include "pipeline.inc"
    .else
    .include "archive.inc"
    .endif

.Lpipe_error:
    mov     w0, #2
    send    pipe_error, pipe_len
    b       .Lbad
.Lfork_error:
    mov     w0, #2
    send    fork_error, fork_len
.Lbad:
    mov     w0, #1
    b       .Lexit
.Lok:
    mov     w0, wzr
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits

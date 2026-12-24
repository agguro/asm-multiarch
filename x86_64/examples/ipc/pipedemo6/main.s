# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Select an acknowledged byte stream or a command pipeline.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../pipe.inc"
    .ifdef  pipeline
    .include "pipeline.inc"
    .else
    .include "archive.inc"
    .endif

.Lpipe_error:
    movl    $2, %edi
    send    pipe_error, pipe_len
    jmp     .Lbad
.Lfork_error:
    movl    $2, %edi
    send    fork_error, fork_len
.Lbad:
    movl    $1, %edi
    jmp     .Lexit
.Lok:
    xorl    %edi, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits

// =============================================================================
// Project:      asm-linux-maintenance
// File:         cwd.inc
// Description:  Acquire a getcwd buffer from a privately owned process break.
// Architecture: AArch64 | Armv8-A Linux LP64
// =============================================================================

    .equ    SYS_BRK, 214
    .equ    SYS_GETCWD, 17
    .equ    ERANGE, 34

// Supply a positive immediate step and two local failure labels.
// Return x0 byte count including NUL and x19 original break and path.
// Clobbers x0, x1, x8, x19, x20 and NZCV. Release on every path.
    .macro  cwd_acquire step, memory_error, path_error
    mov     x0, xzr
    mov     x8, #SYS_BRK
    svc     #0
    mov     x19, x0
    mov     x20, x0
.Lgrow\@:
    adds    x20, x20, #\step
    b.cs    \memory_error
    mov     x0, x20
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x20                 // Linux returns the actual new break
    b.ne    \memory_error
    mov     x0, x19
    sub     x1, x20, x19
    mov     x8, #SYS_GETCWD
    svc     #0
    cmn     x0, #ERANGE             // Growing cannot fix a removed directory
    b.eq    .Lgrow\@
    tbnz    x0, #63, \path_error
    .endm

// Restore x19 as the program break. Set exit status w21 to one on failure.
// Clobber x0, x8 and NZCV. The acquired path becomes invalid.
    .macro  cwd_release
    mov     x0, x19
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x19
    csinc   w21, w21, wzr, eq
    .endm

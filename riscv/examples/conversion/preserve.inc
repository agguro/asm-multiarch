# =============================================================================
# Project:      asm-linux-maintenance
# File:         preserve.inc
# Description:  Preserve the private formatter register contract.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

# All four leaf formatters may use a0-a7 and t0-t3. The public
# interface preserves these in addition to the psABI saved registers.
    .macro  preserve
    addi    sp, sp, -96
    .cfi_def_cfa_offset 96
    .irp    i, 0, 1, 2, 3, 4, 5, 6, 7
    sd      a\i, 8*\i(sp)
    .endr
    .irp    i, 0, 1, 2, 3
    sd      t\i, 64+8*\i(sp)
    .endr
    .endm
    .macro  restore
    .irp    i, 0, 1, 2, 3
    ld      t\i, 64+8*\i(sp)
    .endr
    .irp    i, 0, 1, 2, 3, 4, 5, 6, 7
    ld      a\i, 8*\i(sp)
    .endr
    addi    sp, sp, 96
    .cfi_def_cfa_offset 0
    .endm

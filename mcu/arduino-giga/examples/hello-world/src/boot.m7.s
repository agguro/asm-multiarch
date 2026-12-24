@ Start M4 using volatile boot registers only; no option-byte writes.
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"

.section .text.boot_m4, "ax", %progbits
.global boot_m4
.thumb_func
.type boot_m4, %function
boot_m4:
    @ Enable SYSCFG and the D2 SRAM banks.
    ldr  r0, =RCC_APB4ENR
    ldr  r1, [r0]
    orr  r1, r1, #RCC_SYSCFG_ENABLE
    str  r1, [r0]
    ldr  r1, [r0]

    ldr  r0, =RCC_AHB2ENR
    ldr  r1, [r0]
    orr  r1, r1, #RCC_D2_SRAM_ENABLE
    str  r1, [r0]
    ldr  r1, [r0]

    @ Do not start a visibly empty or invalid M4 reset vector.
    ldr  r0, =CM4_FLASH_BASE
    ldr  r1, [r0, #4]
    tst  r1, #1
    beq  .Ldone
    bic  r1, r1, #1
    ldr  r2, =CM4_FLASH_BASE
    cmp  r1, r2
    blo  .Ldone
    ldr  r2, =0x08200000
    cmp  r1, r2
    bhs  .Ldone

    @ BCM4_ADD0 occupies the upper half of SYSCFG_UR3.
    ldr  r0, =SYSCFG_UR3
    ldr  r1, [r0]
    ldr  r2, =CM4_BOOT_MASK
    bic  r1, r1, r2
    ldr  r2, =CM4_FLASH_BASE
    orr  r1, r1, r2
    str  r1, [r0]
    dsb  sy

    @ Release M4 from reset/hold.
    ldr  r0, =RCC_GCR
    ldr  r1, [r0]
    orr  r1, r1, #RCC_BOOT_C2
    str  r1, [r0]
    dsb  sy
.Ldone:
    bx lr
.size boot_m4, .-boot_m4
.ltorg

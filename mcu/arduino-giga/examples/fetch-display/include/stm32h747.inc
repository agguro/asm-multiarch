@ STM32H747 dual-core registers used by the bare-metal boot helper.
.equ RCC_GCR,             0x580244a0
.equ RCC_APB4ENR,         0x580244f4
.equ RCC_AHB2ENR,         0x580244dc
.equ RCC_SYSCFG_ENABLE,   (1 << 1)
.equ RCC_D2_SRAM_ENABLE,  (7 << 29)
.equ RCC_BOOT_C2,         (1 << 3)
.equ SYSCFG_UR3,          0x5800070c
.equ CM4_BOOT_MASK,       0xffff0000
.equ CM4_FLASH_BASE,      0x08100000

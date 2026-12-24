/* Final 16 KiB of D2 SRAM, minus the 32-byte shared descriptor. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08100000, LENGTH = 1024K
    RAM   (rwx) : ORIGIN = 0x30044020, LENGTH = 0x3fe0
}
INCLUDE linker/sections.ld

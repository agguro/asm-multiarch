/* M4 owns D2 SRAM; no overlap with the default M7 AXI SRAM. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08100000, LENGTH = 1024K
    RAM   (rwx) : ORIGIN = 0x30000000, LENGTH = 288K
}
INCLUDE linker/sections.ld

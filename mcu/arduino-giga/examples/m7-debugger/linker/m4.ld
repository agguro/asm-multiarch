/* Same reserved D2 SRAM region as m4-draw; mailbox occupies first 0x500. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08100000, LENGTH = 1024K
    RAM   (rwx) : ORIGIN = 0x30044500, LENGTH = 0x3b00
}
INCLUDE ../m4-draw/linker/sections.ld

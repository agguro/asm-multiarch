/* GIGA 50/50 application split; keep Arduino bootloader intact. */
ENTRY(reset_handler)
MEMORY {
    FLASH (rx)  : ORIGIN = 0x08040000, LENGTH = 768K
    RAM   (rwx) : ORIGIN = 0x24000000, LENGTH = 512K
}
INCLUDE linker/sections.ld

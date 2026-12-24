@ =============================================================================
@ BLE mailbox: M7 request and M4 response occupy separate cache lines.
@ =============================================================================
.equ BLE_MAILBOX,       0x38000000
.equ BLE_MAGIC,         0x31454C42
.equ BLE_FB,            4
.equ BLE_WIDTH,         8
.equ BLE_HEIGHT,        12
.equ BLE_SEQ,           32
.equ BLE_STATE,         36
.equ BLE_COUNT,         40
.equ BLE_ACK,           64
.equ BLE_ADDRESS,       96
.equ BLE_MESSAGE,       128
.equ BLE_ADVERTISING,   1
.equ BLE_CONNECTED,     2
.equ BLE_ERROR,         3
.equ BLE_RCC_AHB4LPENR, 0x58024508
.equ BLE_SRAM4LPEN,     (1 << 29)

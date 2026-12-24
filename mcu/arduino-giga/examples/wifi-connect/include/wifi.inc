@ =============================================================================
@ Wi-Fi status mailbox: M7 request and M4 response in different cache lines.
@ =============================================================================
.equ WIFI_MAILBOX,    0x38000000
.equ WIFI_MAGIC,      0x31494657
.equ WIFI_FB,         4
.equ WIFI_WIDTH,      8
.equ WIFI_HEIGHT,     12
.equ WIFI_SEQ,        32
.equ WIFI_STATE,      36
.equ WIFI_IP,         40
.equ WIFI_RSSI,       44
.equ WIFI_ATTEMPTS,   48
.equ WIFI_RAW,        52
.equ WIFI_ACK,        64
.equ WIFI_SSID,       96
.equ WIFI_CONNECTING, 1
.equ WIFI_CONNECTED,  2
.equ WIFI_DHCP,       3
.equ WIFI_RETRY,      4
.equ WIFI_RETRY_MS,   15000
.equ WIFI_POLL_MS,    1000
@ C++ sample structure (three consecutive 32-bit fields).
.equ SAMPLE_IP,       0
.equ SAMPLE_RSSI,     4
.equ SAMPLE_RAW,      8

@ SRAM4 (D3) is always clocked in run mode; retain its sleep clock.
.equ WIFI_RCC_AHB4LPENR, 0x58024508
.equ WIFI_SRAM4LPEN, (1 << 29)

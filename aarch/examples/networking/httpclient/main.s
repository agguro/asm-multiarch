// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Request index.php and receive through a program-break buffer.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    chunk_size, 4096
    .equ    heap_buffer, 1
    .section .rodata
    .balign 8
timeout:
    .quad   1, 0                        // timeval in seconds and microseconds
request:
    .ascii  "GET /index.php HTTP/1.1\n"
    .ascii  "User-Agent: curl/7.68.0\nHost: localhost\n\n\n"
    .equ    request_len, .-request
    .include "networking/stream_client.inc"

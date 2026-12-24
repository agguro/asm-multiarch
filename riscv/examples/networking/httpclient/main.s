# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Request index.php and receive through a program-break buffer.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    chunk_size, 4096
    .equ    heap_buffer, 1
    .section .rodata
    .balign 8
timeout:
    .quad   1, 0                    # timeval in seconds and microseconds
request:
    .ascii  "GET /index.php HTTP/1.1\n"
    .ascii  "User-Agent: curl/7.68.0\nHost: localhost\n\n\n"
request_end:
    .include "networking/stream_client.inc"

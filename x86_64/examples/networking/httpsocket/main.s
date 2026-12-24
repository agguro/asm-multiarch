# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Stream the httpsocket fixture reply in 10240-byte blocks.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    chunk_size, 10240
    .section .rodata
request:
    .ascii  "GET /tests/fitnessmegashop/index.php HTTP/1.1\n"
    .ascii  "Host: localhost\n"
    .ascii  "User-Agent: Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:34.0) Gecko/20100101 Firefox/34.0\n"
    .ascii  "\n"
    .ascii  "\n"
    .ascii  "\n"
    .equ    request_len, .-request
    .include "networking/stream_client.inc"

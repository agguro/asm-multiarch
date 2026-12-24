# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Stream the sockettest fixture reply in 1000-byte blocks.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    chunk_size, 1000
    .section .rodata
request:
    .ascii  "GET /hello.html HTTP/1.1\n"
    .ascii  "User-Agent: Mozilla/4.0 (compatible; MSIE5.01; Windows NT)\n"
    .ascii  "Host: localhost\n"
    .ascii  "Accept-Language: en-us\n"
    .ascii  "Connection: Keep-Alive\n"
    .ascii  "\n"
    .equ    request_len, .-request
    .include "networking/stream_client.inc"

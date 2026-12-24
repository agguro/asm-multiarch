// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Stream the socket fixture reply in 100-byte blocks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    chunk_size, 100
    .section .rodata
request:
    .ascii  "GET / HTTP/1.1\n"
    .ascii  "Host: localhost:4444\n"
    .ascii  "User-Agent: Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:34.0) Gecko/20100101 Firefox/34.0\n"
    .ascii  "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8\n"
    .ascii  "Accept-Language: en-US,en;q=0.5\n"
    .ascii  "Cookie: dummycookie1=dummyvalue1;dummycookie2=dummyvalue2;\n"
    .ascii  "Connection: keep-alive\n"
    .ascii  "postvar1=postvalue1&postvar2=potvalue2&postvarn=postvaluen\n"
    .ascii  "\n"
    .equ    request_len, .-request
    .include "networking/stream_client.inc"

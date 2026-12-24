// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Stream a local fixture reply to a VIES-style form request.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    chunk_size, 1000
    .section .rodata
request:
    .ascii  "POST /taxation_customs/vies/vatResponse.html HTTP/1.1\r\n"
    .ascii  "Host: localhost\r\nUser-Agent: asm-linux-fixture\r\n"
    .ascii  "Accept: application/json,text/html\r\n"
    .ascii  "Accept-Language: en-US,en;q=0.5\r\n"
    .ascii  "Referer: http://localhost/taxation_customs/vies/vieshome.do\r\n"
    .ascii  "Connection: close\r\nContent-Type: application/x-www-form-urlencoded\r\n"
    .ascii  "Content-Length: "
    .byte   48+body_len/10, 48+body_len%10
    .ascii  "\r\n\r\n"
body:
    .ascii  "memberStateCode=XX&number=0000000000&action=check&check=Verify"
    .equ    body_len, .-body
    .equ    request_len, .-request
    .include "networking/stream_client.inc"

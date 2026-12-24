# ==============================================================================
# Project:     Bare-metal GBM Monte Carlo Engine
# File:        fetch-ticker.s
# Author:      agguro
# Date:        August 19, 2026 
# Description: Self-Contained SSL Yahoo JSON Extractor & Packed Binary Writer.
#              Downloads market data over HTTPS using OpenSSL BIO layers, 
#              allocates dynamic memory via mmap for massive JSON payloads (100y+),
#              smart-routes 'max' requests to period1=0 for absolute IPO history,
#              parses arrays synchronously with forward-fill safety, and dumps binary structs.
#              Struct Layout: [8-byte uint64_t epoch timestamp] [8-byte double]
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
#
# Copyright 2026 agguro
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#       http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# ==============================================================================

.section .rodata
    # --------------------------------------------------------------------------
    # NETWORK CONSTANTS & HTTP TEMPLATES
    # --------------------------------------------------------------------------
    tls_hostname: .asciz "query2.finance.yahoo.com"
    temp_suffix: .asciz ".tmp.XXXXXX"
    err_network: .asciz "[NETWORK ERROR] TLS verification, transport, or response validation failed.\n"
    .set ERR_NETWORK_LEN, . - err_network - 1
    host:        .asciz "query2.finance.yahoo.com:443"
    
    # Standard range-based request template (e.g. 10y, 1d)
    req_fmt_range: .asciz "GET /v8/finance/chart/%s?range=%s&interval=%s HTTP/1.1\r\nHost: query2.finance.yahoo.com\r\nUser-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36\r\nAccept: application/json\r\nConnection: close\r\n\r\n"
    
    # Absolute epoch-based request template for 'max' (period1=0 forces absolute IPO history)
    req_fmt_epoch: .asciz "GET /v8/finance/chart/%s?period1=0&period2=9999999999&interval=%s HTTP/1.1\r\nHost: query2.finance.yahoo.com\r\nUser-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36\r\nAccept: application/json\r\nConnection: close\r\n\r\n"
    
    # Magic comparison string to detect 'max' argument
    str_max_arg:    .asciz "max"
    
    ext_bin:        .asciz ".ticker"
    
    # --------------------------------------------------------------------------
    # OUTPUT MESSAGES
    # --------------------------------------------------------------------------
    err_args:   .asciz "Usage: ./fetch_ticker <TICKER> <RANGE> <INTERVAL>\n"
    .set ERR_ARGS_LEN, . - err_args

    msg_conn:   .asciz "Connecting to Yahoo Finance Secure API...\n"
    msg_done:   .asciz "Binary stream safely structured and dumped to: %s (%lu records)\n"
    
    err_prefix: .asciz "\n[YAHOO API ERROR] Response Failed: "
    .set ERR_PREFIX_LEN, . - err_prefix

    err_empty:  .asciz "\n[ERROR] Yahoo API returned no data records. Check parameters.\n"
    .set ERR_EMPTY_LEN, . - err_empty

    err_newline:.asciz "\n"

    # --------------------------------------------------------------------------
    # PARSING NEEDLES (Substrings to search for in the JSON payload)
    # --------------------------------------------------------------------------
    sig_error:     .asciz "\"result\":null"
    sig_desc:      .asciz "\"description\":\""
    sig_timestamp: .asciz "\"timestamp\":["
    sig_close:     .asciz "\"close\":["
    str_null:      .asciz "null"

    # OpenSSL BIO Control Macros
    BIO_C_SET_CONNECT = 100
    BIO_C_DO_STATE_MACHINE = 101

.section .data
    # --------------------------------------------------------------------------
    # GLOBAL POINTERS & STATE VARIABLES
    # --------------------------------------------------------------------------
    .align 8
    ctx:                  .quad 0     # OpenSSL context pointer
    bio:                  .quad 0     # OpenSSL BIO pointer
    ssl: .quad 0
    body_ptr: .quad 0
    body_len: .quad 0
    temp_active: .quad 0
    file_fd:              .quad -1     # File descriptor for binary output
    total_read:           .quad 0     # Counter for bytes read from network
    
    # Dynamic mmap allocation pointers and sizes
    stream_buf_ptr:       .quad 0     # Pointer to mmap'd JSON stream buffer (64 MB)
    ts_pool_ptr:          .quad 0     # Pointer to mmap'd timestamp pool (4 MB)
    price_pool_ptr:       .quad 0     # Pointer to mmap'd price pool (4 MB)

.section .bss
    # --------------------------------------------------------------------------
    # SMALL UNINITIALIZED BUFFERS
    # --------------------------------------------------------------------------
    .align 16
    filename:   .skip 64              # Output filename buffer (e.g. "AAPL.ticker")
    tempname: .skip 80
    request:    .skip 2048            # Formatted HTTP GET request buffer

.section .text
.globl _start

_start:
    # ==========================================================================
    # 1. INIT & ARGUMENT PARSING
    # ==========================================================================
    movq    %rsp, %rbp                # Save base stack pointer
    andq    $-16, %rsp                # Align stack to 16-byte boundary (SysV ABI rule)
    
    # Reserve 16 bytes of local stack space to safely pass pointers to libc later
    subq    $16, %rsp          
    
    # Validate argument count (argc)
    movq    (%rbp), %rdi              # Load argc from original stack
    cmpq    $4, %rdi                  # Expecting 4 args: [prog] [TICKER] [RANGE] [INTERVAL]
    jne     .L_arg_error              # If not 4, jump to error handler
    
    # Load argument strings into persistent registers
    movq    16(%rbp), %r12            # argv[1] -> Ticker symbol (e.g. "AAPL")
    movq    24(%rbp), %r13            # argv[2] -> Time range (e.g. "max" or "100y")
    movq    32(%rbp), %r14            # argv[3] -> Interval (e.g. "1d")

    # Bound and restrict request components before filename/request formatting.
    movq %r12, %rdi
    movl $48, %esi
    call .L_validate_arg
    testl %eax, %eax
    jz .L_arg_error
    movq %r13, %rdi
    movl $64, %esi
    call .L_validate_arg
    testl %eax, %eax
    jz .L_arg_error
    movq %r14, %rdi
    movl $64, %esi
    call .L_validate_arg
    testl %eax, %eax
    jz .L_arg_error

    # ==========================================================================
    # 2. DYNAMIC MEMORY ALLOCATION (MMAP)
    # ==========================================================================
    # Allocate 64 MB for incoming JSON stream
    movq    $9, %rax                  # Syscall: mmap
    xorq    %rdi, %rdi                # addr = NULL
    movq    $67108864, %rsi           # length = 64 MB
    movl    $3, %edx                  # prot = PROT_READ | PROT_WRITE
    movl    $34, %r10d                # flags = MAP_PRIVATE | MAP_ANONYMOUS
    movq    $-1, %r8                  # fd = -1
    xorq    %r9, %r9                  # offset = 0
    syscall
    testq   %rax, %rax                # Check if mmap failed
    js      .L_exit_err
    movq    %rax, stream_buf_ptr(%rip)

    # Allocate 4 MB for timestamp pool (~524,000 timestamps)
    movq    $9, %rax
    xorq    %rdi, %rdi
    movq    $4194304, %rsi            # length = 4 MB
    movl    $3, %edx
    movl    $34, %r10d
    movq    $-1, %r8
    xorq    %r9, %r9
    syscall
    testq   %rax, %rax
    js      .L_exit_err
    movq    %rax, ts_pool_ptr(%rip)

    # Allocate 4 MB for price pool (~524,000 double prices)
    movq    $9, %rax
    xorq    %rdi, %rdi
    movq    $4194304, %rsi            # length = 4 MB
    movl    $3, %edx
    movl    $34, %r10d
    movq    $-1, %r8
    xorq    %r9, %r9
    syscall
    testq   %rax, %rax
    js      .L_exit_err
    movq    %rax, price_pool_ptr(%rip)

    # ==========================================================================
    # 3. PREPARE STRINGS (Filename and Smart HTTP Request Routing)
    # ==========================================================================
    # strcpy(filename, argv[1])
    leaq    filename(%rip), %rdi      # Dest: filename buffer
    movq    %r12, %rsi                # Src: Ticker string
    call    strcpy@PLT
    
    # strcat(filename, ".ticker")
    leaq    filename(%rip), %rdi      # Dest: filename buffer
    leaq    ext_bin(%rip), %rsi       # Src: ".ticker" extension
    call    strcat@PLT

    # Check if argv[2] equals "max" to apply epoch bypass
    movq    %r13, %rdi                # Arg 1: argv[2] (range string)
    leaq    str_max_arg(%rip), %rsi   # Arg 2: "max"
    call    strcmp@PLT
    testq   %rax, %rax                # If strcmp == 0, user requested 'max'
    jz      .L_format_epoch_request

    # --- Standard Range Format (e.g. 10y, 1d) ---
    leaq    request(%rip), %rdi       # Arg 1: Target buffer
    leaq    req_fmt_range(%rip), %rsi # Arg 2: Range format string
    movq    %r12, %rdx                # Arg 3: %s -> Ticker
    movq    %r13, %rcx                # Arg 4: %s -> Range
    movq    %r14, %r8                 # Arg 5: %s -> Interval
    xorq    %rax, %rax                # 0 floating point arguments
    jmp     .L_do_sprintf

.L_format_epoch_request:
    # --- Absolute Epoch Format for 'max' (period1=0 bypasses Yahoo range limits) ---
    leaq    request(%rip), %rdi       # Arg 1: Target buffer
    leaq    req_fmt_epoch(%rip), %rsi # Arg 2: Epoch format string
    movq    %r12, %rdx                # Arg 3: %s -> Ticker
    movq    %r14, %rcx                # Arg 4: %s -> Interval (takes RCX place in 2-arg format)
    xorq    %rax, %rax                # 0 floating point arguments

.L_do_sprintf:
    call    sprintf@PLT

    # Print connection message
    leaq    msg_conn(%rip), %rdi      # Arg 1: Message string
    xorq    %rax, %rax                # 0 floating point arguments
    call    printf@PLT

    # ==========================================================================
    # 4. OPENSSL NETWORK CONNECTION
    # ==========================================================================
    xorl %edi, %edi
    xorl %esi, %esi
    call OPENSSL_init_ssl@PLT
    cmpl $1, %eax
    jne .L_network_error
    call TLS_client_method@PLT
    movq %rax, %rdi
    call SSL_CTX_new@PLT
    movq %rax, ctx(%rip)
    testq %rax, %rax
    jz .L_network_error
    movq %rax, %rdi
    movl $1, %esi                    # SSL_VERIFY_PEER
    xorl %edx, %edx
    call SSL_CTX_set_verify@PLT
    movq ctx(%rip), %rdi
    call SSL_CTX_set_default_verify_paths@PLT
    cmpl $1, %eax
    jne .L_network_error
    movq ctx(%rip), %rdi
    call BIO_new_ssl_connect@PLT
    movq %rax, bio(%rip)
    testq %rax, %rax
    jz .L_network_error
    movq %rax, %rdi
    movl $110, %esi                  # BIO_C_GET_SSL
    xorl %edx, %edx
    leaq ssl(%rip), %rcx
    call BIO_ctrl@PLT
    testq %rax, %rax
    jle .L_network_error
    cmpq $0, ssl(%rip)
    je .L_network_error
    # Do not let OpenSSL configuration turn unauthenticated TCP EOF into EOF.
    movq ssl(%rip), %rdi
    movl $128, %esi                  # SSL_OP_IGNORE_UNEXPECTED_EOF (OpenSSL 3)
    call SSL_clear_options@PLT
    movq ssl(%rip), %rdi
    movl $4, %esi                    # X509_CHECK_FLAG_NO_PARTIAL_WILDCARDS
    call SSL_set_hostflags@PLT
    movq ssl(%rip), %rdi
    leaq tls_hostname(%rip), %rsi
    call SSL_set1_host@PLT
    cmpl $1, %eax
    jne .L_network_error
    movq ssl(%rip), %rdi
    movl $55, %esi                   # SSL_CTRL_SET_TLSEXT_HOSTNAME
    xorl %edx, %edx                  # TLSEXT_NAMETYPE_host_name
    leaq tls_hostname(%rip), %rcx
    call SSL_ctrl@PLT
    cmpq $1, %rax
    jne .L_network_error
    movq bio(%rip), %rdi
    movl $BIO_C_SET_CONNECT, %esi
    xorl %edx, %edx
    leaq host(%rip), %rcx
    call BIO_ctrl@PLT
    cmpq $1, %rax
    jne .L_network_error
.L_handshake:
    movq bio(%rip), %rdi
    movl $BIO_C_DO_STATE_MACHINE, %esi
    xorl %edx, %edx
    xorl %ecx, %ecx
    call BIO_ctrl@PLT
    testq %rax, %rax
    jg .L_handshake_done
    call .L_bio_retry
    testl %eax, %eax
    jnz .L_handshake
    jmp .L_network_error
.L_handshake_done:
    movq ssl(%rip), %rdi
    call SSL_get_verify_result@PLT
    testq %rax, %rax                 # X509_V_OK; peer verification enforced above
    jnz .L_network_error

    # ==========================================================================
    # 5. SEND HTTP REQUEST & RECEIVE RESPONSE
    # ==========================================================================
    leaq request(%rip), %rdi
    call strlen@PLT
    movq %rax, %r13
    leaq request(%rip), %r12
.L_send_loop:
    movq bio(%rip), %rdi
    movq %r12, %rsi
    movl %r13d, %edx
    call BIO_write@PLT
    testl %eax, %eax                 # BIO returns int, not long
    jle .L_write_retry
    movl %eax, %eax
    addq %rax, %r12
    subq %rax, %r13
    jnz .L_send_loop
    jmp .L_accumulation_loop
.L_write_retry:
    call .L_bio_retry
    testl %eax, %eax
    jnz .L_send_loop
    jmp .L_network_error

.L_accumulation_loop:
    movq $67108863, %rdx             # Leave room for NUL
    subq total_read(%rip), %rdx
    jz .L_network_error
    cmpq $4096, %rdx
    jbe .L_read_size_ready
    movl $4096, %edx
.L_read_size_ready:
    movq stream_buf_ptr(%rip), %rsi
    addq total_read(%rip), %rsi
    movq bio(%rip), %rdi
    call BIO_read@PLT
    testl %eax, %eax
    jle .L_read_end
    movl %eax, %eax
    addq %rax, total_read(%rip)
    jmp .L_accumulation_loop
.L_read_end:
    movl %eax, %ebx
    call .L_bio_retry
    testl %eax, %eax
    jnz .L_accumulation_loop
    testl %ebx, %ebx
    jnz .L_network_error             # Non-retryable negative result is fatal
    # Only authenticated close_notify is EOF. TCP EOF / TLS alerts are fatal.
    movq ssl(%rip), %rdi
    call SSL_get_shutdown@PLT
    testl $2, %eax                   # SSL_RECEIVED_SHUTDOWN
    jz .L_network_error
    movq stream_buf_ptr(%rip), %rdi
    movq total_read(%rip), %rsi
    call .L_validate_http
    testq %rax, %rax
    jz .L_network_error
    movq %rax, body_ptr(%rip)
    movq %rdx, body_len(%rip)
    movb $0, (%rax,%rdx)
    movq %rax, %rdi
    movq %rdx, %rsi
    call .L_validate_json
    testl %eax, %eax
    jz .L_network_error

    # Check if JSON payload contains an API application error ("result":null)
    movq    body_ptr(%rip), %rdi
    leaq    sig_error(%rip), %rsi
    call    strstr@PLT
    testq   %rax, %rax                # Did strstr find the error signature?
    jnz     .L_handle_yahoo_error     # If Not NULL, API refused the ticker parameters

    # ==========================================================================
    # 7. EXTRACT TIMESTAMPS & PRICES SYNCHRONOUSLY
    # ==========================================================================
    # Locate '"timestamp":[' array inside the JSON text
    movq    body_ptr(%rip), %rdi
    leaq    sig_timestamp(%rip), %rsi
    call    strstr@PLT
    testq   %rax, %rax
    jz      .L_handle_empty_payload
    
    addq    $13, %rax                 # Move pointer past '"timestamp":['
    movq    %rax, %r12                # r12 = Timestamp Text Cursor

    # Locate '"close":[' array inside the JSON text right away
    movq    body_ptr(%rip), %rdi
    leaq    sig_close(%rip), %rsi
    call    strstr@PLT
    testq   %rax, %rax
    jz      .L_handle_empty_payload
    
    addq    $9, %rax                  # Move pointer past '"close":['
    movq    %rax, %r13                # r13 = Price Text Cursor

    xorq %r14, %r14
.L_parse_sync_loop:
    movq %r12, %rdi
    call .L_skip_space
    movq %rdi, %r12
    movq %r13, %rdi
    call .L_skip_space
    movq %rdi, %r13
    cmpb $93, (%r12)
    je .L_arrays_done
    cmpq $524288, %r14
    jae .L_network_error
    cmpb $48, (%r12)
    jb .L_network_error
    cmpb $57, (%r12)
    ja .L_network_error
    call __errno_location@PLT
    movl $0, (%rax)
    movq %r12, %rdi
    movq %rsp, %rsi
    movl $10, %edx
    call strtoull@PLT
    movq ts_pool_ptr(%rip), %rcx
    movq %rax, (%rcx,%r14,8)
    movq (%rsp), %r12
    call __errno_location@PLT
    cmpl $0, (%rax)
    jne .L_network_error
    movq %r13, %rdi
    leaq str_null(%rip), %rsi
    movl $4, %edx
    call strncmp@PLT
    testl %eax, %eax
    jnz .L_price_number
    pxor %xmm0, %xmm0
    testq %r14, %r14
    jz .L_null_price
    movq price_pool_ptr(%rip), %rcx
    movsd -8(%rcx,%r14,8), %xmm0
.L_null_price:
    addq $4, %r13
    jmp .L_price_ready
.L_price_number:
    call __errno_location@PLT
    movl $0, (%rax)
    movq %r13, %rdi
    movq %rsp, %rsi
    call strtod@PLT
    cmpq %r13, (%rsp)
    je .L_network_error
    movq (%rsp), %r13
    movq %xmm0, %rbx
    call __errno_location@PLT
    cmpl $0, (%rax)
    jne .L_network_error
    movq %rbx, %xmm0
    movq %rbx, %rax
    shrq $52, %rax
    andl $2047, %eax
    cmpl $2047, %eax
    je .L_network_error
.L_price_ready:
    movq price_pool_ptr(%rip), %rcx
    movsd %xmm0, (%rcx,%r14,8)
    incq %r14
    movq %r12, %rdi
    call .L_skip_space
    movq %rdi, %r12
    movq %r13, %rdi
    call .L_skip_space
    movq %rdi, %r13
    cmpb $93, (%r12)
    je .L_arrays_done
    cmpb $44, (%r12)
    jne .L_network_error
    cmpb $44, (%r13)
    jne .L_network_error
    incq %r12
    incq %r13
    # A comma must be followed by another record, never a trailing bracket.
    movq %r12, %rdi
    call .L_skip_space
    cmpb $93, (%rdi)
    je .L_network_error
    jmp .L_parse_sync_loop
.L_arrays_done:
    cmpb $93, (%r13)
    jne .L_network_error
    jmp .L_serialize_output

# ==============================================================================
# 8. BINARY SERIALIZATION (WRITE TO DISK)
# ==============================================================================
.L_serialize_output:
    # Ensure we actually extracted data
    testq   %r14, %r14
    jz      .L_handle_empty_payload

    # Stage in the destination directory; rename only after all writes succeed.
    leaq tempname(%rip), %rdi
    leaq filename(%rip), %rsi
    call strcpy@PLT
    leaq tempname(%rip), %rdi
    leaq temp_suffix(%rip), %rsi
    call strcat@PLT
    leaq tempname(%rip), %rdi
    call mkstemp@PLT
    testl %eax, %eax
    js .L_network_error
    movl %eax, %eax
    movq %rax, file_fd(%rip)
    movq $1, temp_active(%rip)

    xorq    %r15, %r15                # Reset loop counter
.L_write_records:
    cmpq    %r14, %r15                # Have we written all records?
    jge     .L_finish_binary

    # Fetch Timestamp
    movq    ts_pool_ptr(%rip), %rax
    movq    (%rax,%r15,8), %r12       # r12 = ts_pool[i]

    # Fetch Price
    movq    price_pool_ptr(%rip), %rax
    movq    (%rax,%r15,8), %r13       # r13 = price_pool[i]

    # Build 16-byte packed struct on stack
    subq    $16, %rsp
    movq    %r12, (%rsp)              # Write 8-byte uint64_t timestamp
    movq    %r13, 8(%rsp)             # Write 8-byte double price

    movq %rsp, %r12
    movl $16, %r13d
.L_file_write:
    movl $1, %eax
    movq file_fd(%rip), %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    syscall
    cmpq $-4, %rax                   # EINTR
    je .L_file_write
    testq %rax, %rax
    jle .L_file_write_error
    addq %rax, %r12
    subq %rax, %r13
    jnz .L_file_write
    addq $16, %rsp
    incq    %r15                      # Increment counter
    jmp     .L_write_records          # Loop

.L_finish_binary:
    movq file_fd(%rip), %rdi
    call fsync@PLT
    testl %eax, %eax
    jnz .L_network_error
    movq file_fd(%rip), %rdi
    call close@PLT
    movq $-1, file_fd(%rip)
    testl %eax, %eax
    jnz .L_network_error
    leaq tempname(%rip), %rdi
    leaq filename(%rip), %rsi
    call rename@PLT
    testl %eax, %eax
    jnz .L_network_error
    movq $0, temp_active(%rip)

    # Print success message
    leaq    msg_done(%rip), %rdi
    leaq    filename(%rip), %rsi
    movq    %r14, %rdx                # Arg 3: Record count
    xorq    %rax, %rax
    call    printf@PLT
    
    jmp     .L_shutdown_crypto_success

# ==============================================================================
# 9. DIAGNOSTIC EXITS & RUNTIME ERROR TRAWLS
# ==============================================================================
.L_handle_yahoo_error:
    # Search for "description":" string in JSON to find API error details
    movq    body_ptr(%rip), %rdi
    leaq    sig_desc(%rip), %rsi
    call    strstr@PLT
    testq   %rax, %rax
    jz      .L_shutdown_crypto_err    # Fallback if description is missing
    
    addq    $15, %rax                 # Skip past '"description":"'
    movq    %rax, %r12                

    # Print Error Prefix
    movq    $1, %rax              
    movq    $2, %rdi              
    leaq    err_prefix(%rip), %rsi
    movq    $ERR_PREFIX_LEN, %rdx           
    syscall

    # Character-by-character print until closing quote
    movq    %r12, %r13            
.L_print_err_char:
    cmpb    $0, (%r13)                # End of string?
    je      .L_error_done
    cmpb    $34, (%r13)               # Quote char '"'?
    je      .L_error_done
    
    movq    $1, %rax                  # Syscall: write
    movq    $2, %rdi                  # Target: stderr
    movq    %r13, %rsi                # Character pointer
    movq    $1, %rdx                  # 1 byte
    syscall
    
    incq    %r13                      # Next character
    jmp     .L_print_err_char

.L_error_done:
    leaq    err_newline(%rip), %rsi
    movq    $1, %rdx
    movq    $1, %rax
    syscall
    jmp     .L_shutdown_crypto_err

.L_handle_empty_payload:
    movq    $1, %rax                     
    movq    $2, %rdi                     
    leaq    err_empty(%rip), %rsi
    movq    $ERR_EMPTY_LEN, %rdx                
    syscall
    jmp     .L_shutdown_crypto_err

.L_shutdown_crypto_success:
    # Free BIO and OpenSSL contexts safely
    movq    bio(%rip), %rdi
    call    BIO_free_all@PLT
    movq    ctx(%rip), %rdi
    call    SSL_CTX_free@PLT
    
    addq    $16, %rsp                 # Cleanup local stack frame pointer space
    
    # syscall(SYS_exit, 0)
    movq    $60, %rax                 # Syscall: exit
    xorq    %rdi, %rdi                # Exit code: 0 (Success)
    syscall

.L_file_write_error:
    addq $16, %rsp
.L_network_error:
    movl $1, %eax
    movl $2, %edi
    leaq err_network(%rip), %rsi
    movl $ERR_NETWORK_LEN, %edx
    syscall
.L_shutdown_crypto_err:
    cmpq $-1, file_fd(%rip)
    je .L_no_file_close
    movq file_fd(%rip), %rdi
    call close@PLT
.L_no_file_close:
    cmpq $0, temp_active(%rip)
    je .L_no_temp
    leaq tempname(%rip), %rdi
    call unlink@PLT
.L_no_temp:
    movq    bio(%rip), %rdi
    call    BIO_free_all@PLT
    movq    ctx(%rip), %rdi
    call    SSL_CTX_free@PLT
    
    addq    $16, %rsp                 # Cleanup stack
    
    # syscall(SYS_exit, 1)
    movq    $60, %rax                 # Syscall: exit
    movq    $1, %rdi                  # Exit code: 1 (Error)
    syscall

.L_arg_error:
    movq    $1, %rax                     
    movq    $2, %rdi                     
    leaq    err_args(%rip), %rsi
    movq    $ERR_ARGS_LEN, %rdx
    syscall
    
    addq    $16, %rsp                    
    movq    $60, %rax             
    movq    $1, %rdi                     
    syscall

.L_exit_err:
    addq    $16, %rsp                    
    movq    $60, %rax             
    movq    $1, %rdi                     
    syscall

.size _start, . - _start
.section .note.GNU-stack,"",@progbits
.section .text
# Small internal helpers follow the SysV ABI. All parsers operate on bounded input.
.L_bio_retry:
    subq $8, %rsp
    movq bio(%rip), %rdi
    movl $8, %esi
    call BIO_test_flags@PLT
    addq $8, %rsp
    ret

.L_validate_arg:
    xorl %eax, %eax
    xorl %ecx, %ecx
.L_arg_char:
    movzbl (%rdi,%rcx), %edx
    testb %dl, %dl
    jz .L_arg_end
    cmpq %rsi, %rcx
    jae .L_arg_ret
    cmpb $'A', %dl
    jb .L_arg_lower
    cmpb $'Z', %dl
    jbe .L_arg_next
.L_arg_lower:
    cmpb $'a', %dl
    jb .L_arg_digit
    cmpb $'z', %dl
    jbe .L_arg_next
.L_arg_digit:
    cmpb $'0', %dl
    jb .L_arg_symbol
    cmpb $'9', %dl
    jbe .L_arg_next
.L_arg_symbol:
    cmpb $'.', %dl
    je .L_arg_next
    cmpb $'-', %dl
    je .L_arg_next
    cmpb $'_', %dl
    je .L_arg_next
    cmpb $'^', %dl
    je .L_arg_next
    cmpb $'=', %dl
    jne .L_arg_ret
.L_arg_next:
    incq %rcx
    jmp .L_arg_char
.L_arg_end:
    testq %rcx, %rcx
    setnz %al
.L_arg_ret:
    ret

.L_skip_space:
    movb (%rdi), %al
    cmpb $32, %al
    je .L_space_next
    cmpb $9, %al
    je .L_space_next
    cmpb $10, %al
    je .L_space_next
    cmpb $13, %al
    jne .L_space_done
.L_space_next:
    incq %rdi
    jmp .L_skip_space
.L_space_done:
    ret

# CRLF line: rdi=start, rsi=end; rax=next or zero, rdx=length.
# Bare LF, NUL, and controls other than horizontal tab are rejected.
.L_http_line:
    movq %rdi, %rax
.L_line_scan:
    cmpq %rsi, %rax
    jae .L_line_bad
    movzbl (%rax), %edx
    cmpb $13, %dl
    je .L_line_cr
    cmpb $9, %dl
    je .L_line_next
    cmpb $32, %dl
    jb .L_line_bad
    cmpb $127, %dl
    je .L_line_bad
.L_line_next:
    incq %rax
    jmp .L_line_scan
.L_line_cr:
    leaq 2(%rax), %rdx
    cmpq %rsi, %rdx
    ja .L_line_bad
    cmpb $10, 1(%rax)
    jne .L_line_bad
    subq %rdi, %rax
    movq %rax, %rdx
    leaq 2(%rdi,%rax), %rax
    ret
.L_line_bad:
    xorl %eax, %eax
    ret

# Header syntax: rdi=line, rdx=len; rax=colon or zero.
.L_header_syntax:
    leaq (%rdi,%rdx), %r8
    movq %rdi, %rax
.L_header_char:
    cmpq %r8, %rax
    jae .L_header_bad
    movzbl (%rax), %ecx
    cmpb $':', %cl
    je .L_header_colon
    cmpb $'0', %cl
    jb .L_header_punct
    cmpb $'9', %cl
    jbe .L_header_next
    orb $32, %cl
    cmpb $'a', %cl
    jb .L_header_punct
    cmpb $'z', %cl
    jbe .L_header_next
.L_header_punct:
    movzbl (%rax), %ecx             # Restore punctuation before case folding
    # RFC token punctuation, tested against a fixed character set.
    leaq .L_token_chars(%rip), %r9
.L_header_punct_loop:
    cmpb $0, (%r9)
    je .L_header_bad
    cmpb (%r9), %cl
    je .L_header_next
    incq %r9
    jmp .L_header_punct_loop
.L_header_next:
    incq %rax
    jmp .L_header_char
.L_header_colon:
    cmpq %rdi, %rax
    je .L_header_bad
    ret
.L_header_bad:
    xorl %eax, %eax
    ret

# HTTP validation and in-place dechunking. Returns body pointer/length in rax/rdx.
# Input rdi=buffer, rsi=length. TLS close_notify has already been required.
.L_validate_http:
    pushq %rbx
    pushq %rbp
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    subq $56, %rsp
    movq %rdi, %r12
    leaq (%rdi,%rsi), %r13
    movq $-1, %r14                   # Content-Length absent
    xorl %r15d, %r15d                # Transfer-Encoding absent
    movq %r13, %rsi
    call .L_http_line
    testq %rax, %rax
    jz .L_http_bad
    cmpq $13, %rdx
    jb .L_http_bad
    movq %rax, 0(%rsp)
    movq %rdx, 8(%rsp)
    movq %r12, %rdi
    leaq .L_http10(%rip), %rsi
    movl $7, %edx
    call memcmp@PLT
    testl %eax, %eax
    jnz .L_http_bad
    movzbl 7(%r12), %eax
    movl %eax, 32(%rsp)
    cmpb $'0', 7(%r12)
    je .L_status_version
    cmpb $'1', 7(%r12)
    jne .L_http_bad
.L_status_version:
    cmpl $0x30303220, 8(%r12)        # " 200"
    jne .L_http_bad
    cmpb $32, 12(%r12)
    jne .L_http_bad
    movq 0(%rsp), %r12
.L_headers:
    movq %r12, %rdi
    movq %r13, %rsi
    call .L_http_line
    testq %rax, %rax
    jz .L_http_bad
    movq %rax, 0(%rsp)
    testq %rdx, %rdx
    jz .L_headers_done
    movq %rdx, 8(%rsp)
    movq %r12, %rdi
    call .L_header_syntax
    testq %rax, %rax
    jz .L_http_bad
    movq %rax, %rbp
    subq %r12, %rbp                 # Header name length
    leaq 1(%rax), %rbx
    movq %r12, %rax
    addq 8(%rsp), %rax
.L_value_leading:
    cmpq %rax, %rbx
    jae .L_value_trimmed
    cmpb $32, (%rbx)
    je .L_value_advance
    cmpb $9, (%rbx)
    jne .L_value_trailing
.L_value_advance:
    incq %rbx
    jmp .L_value_leading
.L_value_trailing:
    cmpq %rbx, %rax
    jbe .L_value_trimmed
    cmpb $32, -1(%rax)
    je .L_value_shrink
    cmpb $9, -1(%rax)
    jne .L_value_trimmed
.L_value_shrink:
    decq %rax
    jmp .L_value_trailing
.L_value_trimmed:
    movq %rax, 16(%rsp)             # Value end
    cmpq $14, %rbp
    jne .L_check_te
    movq %r12, %rdi
    leaq .L_cl(%rip), %rsi
    movl $14, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jnz .L_check_te
    cmpq $-1, %r14
    jne .L_http_bad                  # Reject duplicate lengths, even identical
    testq %r15, %r15
    jnz .L_http_bad
    cmpq 16(%rsp), %rbx
    je .L_http_bad
    xorl %r14d, %r14d
.L_length_digit:
    movzbl (%rbx), %eax
    subl $48, %eax
    cmpl $9, %eax
    ja .L_http_bad
    imulq $10, %r14, %r14
    addq %rax, %r14
    cmpq $67108863, %r14
    ja .L_http_bad
    incq %rbx
    cmpq 16(%rsp), %rbx
    jb .L_length_digit
    jmp .L_header_next_line
.L_check_te:
    cmpq $17, %rbp
    jne .L_check_encoding
    movq %r12, %rdi
    leaq .L_te(%rip), %rsi
    movl $17, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jnz .L_check_encoding
    testq %r15, %r15
    jnz .L_http_bad
    cmpq $-1, %r14
    jne .L_http_bad
    movq 16(%rsp), %rax
    subq %rbx, %rax
    cmpq $7, %rax
    jne .L_http_bad
    movq %rbx, %rdi
    leaq .L_chunked(%rip), %rsi
    movl $7, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jnz .L_http_bad
    cmpl $'1', 32(%rsp)
    jne .L_http_bad
    movl $1, %r15d
    jmp .L_header_next_line
.L_check_encoding:
    cmpq $16, %rbp
    jne .L_header_next_line
    movq %r12, %rdi
    leaq .L_ce(%rip), %rsi
    movl $16, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jz .L_http_bad                   # Compressed representations unsupported
.L_header_next_line:
    movq 0(%rsp), %r12
    jmp .L_headers
.L_headers_done:
    movq 0(%rsp), %rbx              # Body start / decoded destination
    movq %rbx, 24(%rsp)
    movq %rbx, %r12
    testq %r15, %r15
    jnz .L_chunk_line
    movq %r13, %rdx
    subq %rbx, %rdx
    cmpq $-1, %r14
    je .L_http_good
    cmpq %r14, %rdx
    jne .L_http_bad
    jmp .L_http_good
.L_chunk_line:
    movq %r12, %rdi
    movq %r13, %rsi
    call .L_http_line
    testq %rax, %rax
    jz .L_http_bad
    testq %rdx, %rdx
    jz .L_http_bad
    movq %rax, 0(%rsp)
    leaq (%r12,%rdx), %rbp
    xorl %r14d, %r14d
    xorl %r15d, %r15d
.L_chunk_hex:
    cmpq %rbp, %r12
    je .L_chunk_size_done
    movzbl (%r12), %eax
    cmpb $';', %al
    je .L_chunk_extension
    subl $48, %eax
    cmpl $9, %eax
    jbe .L_chunk_digit
    movzbl (%r12), %eax
    orl $32, %eax
    subl $97, %eax
    cmpl $5, %eax
    ja .L_http_bad
    addl $10, %eax
.L_chunk_digit:
    shlq $4, %r14
    addq %rax, %r14
    cmpq $67108863, %r14
    ja .L_http_bad
    incl %r15d
    incq %r12
    jmp .L_chunk_hex
.L_chunk_extension:
    # Conservative policy: unsupported chunk extensions are rejected.
    jmp .L_http_bad
.L_chunk_size_done:
    testl %r15d, %r15d
    jz .L_http_bad
    movq 0(%rsp), %r12
    testq %r14, %r14
    jz .L_trailers
    movq %r13, %rax
    subq %r12, %rax
    cmpq $2, %rax
    jb .L_http_bad
    subq $2, %rax
    cmpq %rax, %r14
    ja .L_http_bad
    cmpw $0x0a0d, (%r12,%r14)
    jne .L_http_bad
    movq %rbx, %rdi
    movq %r12, %rsi
    movq %r14, %rdx
    call memmove@PLT
    addq %r14, %rbx
    leaq 2(%r12,%r14), %r12
    jmp .L_chunk_line
.L_trailers:
    movq %r12, %rdi
    movq %r13, %rsi
    call .L_http_line
    testq %rax, %rax
    jz .L_http_bad
    movq %rax, 0(%rsp)
    testq %rdx, %rdx
    jz .L_trailers_done
    movq %r12, %rdi
    call .L_header_syntax
    testq %rax, %rax
    jz .L_http_bad
    subq %r12, %rax
    movq %rax, %rbp
    cmpq $14, %rbp
    jne .L_trailer_te
    movq %r12, %rdi
    leaq .L_cl(%rip), %rsi
    movl $14, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jz .L_http_bad
.L_trailer_te:
    cmpq $17, %rbp
    jne .L_trailer_ce
    movq %r12, %rdi
    leaq .L_te(%rip), %rsi
    movl $17, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jz .L_http_bad
.L_trailer_ce:
    cmpq $16, %rbp
    jne .L_trailer_next
    movq %r12, %rdi
    leaq .L_ce(%rip), %rsi
    movl $16, %edx
    call strncasecmp@PLT
    testl %eax, %eax
    jz .L_http_bad
.L_trailer_next:
    movq 0(%rsp), %r12
    jmp .L_trailers
.L_trailers_done:
    cmpq %r13, %rax
    jne .L_http_bad
    movq %rbx, %rdx
    movq 24(%rsp), %rbx
    subq %rbx, %rdx
.L_http_good:
    movq %rbx, %rax
    jmp .L_http_return
.L_http_bad:
    xorl %eax, %eax
.L_http_return:
    addq $56, %rsp
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbp
    popq %rbx
    ret

.section .rodata
.L_http10: .ascii "HTTP/1."
.L_cl: .ascii "content-length"
.L_te: .ascii "transfer-encoding"
.L_ce: .ascii "content-encoding"
.L_chunked: .ascii "chunked"
.L_token_chars: .asciz "!#$%&'*+-.^_`|~"
.section .text

# Validate one complete JSON object before the existing ticker-field lookup.
# Recursive nesting is limited to 64, bounding stack use on untrusted input.
.L_validate_json:
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %r12
    leaq (%rdi,%rsi), %r13
    xorl %r14d, %r14d
    call .L_json_space
    cmpq %r13, %r12
    jae .L_json_top_bad
    cmpb $'{', (%r12)
    jne .L_json_top_bad
    call .L_json_value
    testl %eax, %eax
    jz .L_json_top_bad
    call .L_json_space
    xorl %eax, %eax
    cmpq %r13, %r12
    sete %al
    jmp .L_json_top_ret
.L_json_top_bad:
    xorl %eax, %eax
.L_json_top_ret:
    popq %r14
    popq %r13
    popq %r12
    ret
.L_json_space:
    cmpq %r13, %r12
    jae .L_json_space_ret
    movb (%r12), %al
    cmpb $32, %al
    je .L_json_space_next
    cmpb $9, %al
    je .L_json_space_next
    cmpb $10, %al
    je .L_json_space_next
    cmpb $13, %al
    jne .L_json_space_ret
.L_json_space_next:
    incq %r12
    jmp .L_json_space
.L_json_space_ret:
    ret
.L_json_value:
    pushq %rbx
    incq %r14
    cmpq $64, %r14
    ja .L_json_value_bad
    call .L_json_space
    cmpq %r13, %r12
    jae .L_json_value_bad
    movb (%r12), %al
    cmpb $'"', %al
    je .L_json_value_string
    cmpb $'{', %al
    je .L_json_object
    cmpb $'[', %al
    je .L_json_array
    cmpb $'t', %al
    je .L_json_true
    cmpb $'f', %al
    je .L_json_false
    cmpb $'n', %al
    je .L_json_null
    call .L_json_number
    jmp .L_json_value_ret
.L_json_value_string:
    call .L_json_string
    jmp .L_json_value_ret
.L_json_object:
    movl $'}', %ebx
    jmp .L_json_container
.L_json_array:
    movl $']', %ebx
.L_json_container:
    incq %r12
    call .L_json_space
    cmpq %r13, %r12
    jae .L_json_value_bad
    cmpb %bl, (%r12)
    je .L_json_container_end
.L_json_member:
    cmpb $'}', %bl
    jne .L_json_element
    cmpq %r13, %r12
    jae .L_json_value_bad
    cmpb $'"', (%r12)
    jne .L_json_value_bad
    call .L_json_string
    testl %eax, %eax
    jz .L_json_value_bad
    call .L_json_space
    cmpq %r13, %r12
    jae .L_json_value_bad
    cmpb $':', (%r12)
    jne .L_json_value_bad
    incq %r12
.L_json_element:
    call .L_json_value
    testl %eax, %eax
    jz .L_json_value_bad
    call .L_json_space
    cmpq %r13, %r12
    jae .L_json_value_bad
    cmpb %bl, (%r12)
    je .L_json_container_end
    cmpb $',', (%r12)
    jne .L_json_value_bad
    incq %r12
    call .L_json_space
    jmp .L_json_member
.L_json_container_end:
    incq %r12
    movl $1, %eax
    jmp .L_json_value_ret
.L_json_true:
    movl $4, %ecx
    leaq .L_true(%rip), %rdi
    jmp .L_json_literal
.L_json_false:
    movl $5, %ecx
    leaq .L_false(%rip), %rdi
    jmp .L_json_literal
.L_json_null:
    movl $4, %ecx
    leaq str_null(%rip), %rdi
.L_json_literal:
    movq %r13, %rax
    subq %r12, %rax
    cmpq %rcx, %rax
    jb .L_json_value_bad
.L_json_literal_char:
    movb (%rdi), %al
    cmpb (%r12), %al
    jne .L_json_value_bad
    incq %rdi
    incq %r12
    decl %ecx
    jnz .L_json_literal_char
    movl $1, %eax
    jmp .L_json_value_ret
.L_json_value_bad:
    xorl %eax, %eax
.L_json_value_ret:
    decq %r14
    popq %rbx
    ret
.L_json_string:
    incq %r12
.L_json_string_char:
    cmpq %r13, %r12
    jae .L_json_leaf_bad
    movzbl (%r12), %eax
    incq %r12
    cmpb $'"', %al
    je .L_json_leaf_good
    cmpb $32, %al
    jb .L_json_leaf_bad
    cmpb $92, %al
    jne .L_json_string_char
    cmpq %r13, %r12
    jae .L_json_leaf_bad
    movb (%r12), %al
    incq %r12
    cmpb $'u', %al
    je .L_json_unicode
    leaq .L_escapes(%rip), %rdx
.L_json_escape_char:
    cmpb $0, (%rdx)
    je .L_json_leaf_bad
    cmpb (%rdx), %al
    je .L_json_string_char
    incq %rdx
    jmp .L_json_escape_char
.L_json_unicode:
    movl $4, %ecx
.L_json_unicode_digit:
    cmpq %r13, %r12
    jae .L_json_leaf_bad
    movzbl (%r12), %eax
    incq %r12
    subl $48, %eax
    cmpl $9, %eax
    jbe .L_json_unicode_next
    movzbl -1(%r12), %eax
    orl $32, %eax
    subl $97, %eax
    cmpl $5, %eax
    ja .L_json_leaf_bad
.L_json_unicode_next:
    decl %ecx
    jnz .L_json_unicode_digit
    jmp .L_json_string_char
.L_json_number:
    cmpb $'-', (%r12)
    jne .L_json_integer
    incq %r12
    cmpq %r13, %r12
    jae .L_json_leaf_bad
.L_json_integer:
    movb (%r12), %al
    cmpb $'0', %al
    je .L_json_zero
    subb $'1', %al
    cmpb $8, %al
    ja .L_json_leaf_bad
.L_json_integer_digits:
    incq %r12
    cmpq %r13, %r12
    jae .L_json_leaf_good
    movb (%r12), %al
    subb $'0', %al
    cmpb $9, %al
    jbe .L_json_integer_digits
    jmp .L_json_fraction
.L_json_zero:
    incq %r12
    cmpq %r13, %r12
    jae .L_json_leaf_good
.L_json_fraction:
    cmpb $'.', (%r12)
    jne .L_json_exponent
    incq %r12
    xorl %ecx, %ecx
.L_json_fraction_digits:
    cmpq %r13, %r12
    jae .L_json_fraction_end
    movb (%r12), %al
    subb $'0', %al
    cmpb $9, %al
    ja .L_json_fraction_end
    incq %r12
    incl %ecx
    jmp .L_json_fraction_digits
.L_json_fraction_end:
    testl %ecx, %ecx
    jz .L_json_leaf_bad
    cmpq %r13, %r12
    jae .L_json_leaf_good
.L_json_exponent:
    movb (%r12), %al
    orb $32, %al
    cmpb $'e', %al
    jne .L_json_leaf_good
    incq %r12
    cmpq %r13, %r12
    jae .L_json_leaf_bad
    cmpb $'+', (%r12)
    je .L_json_exponent_sign
    cmpb $'-', (%r12)
    jne .L_json_exponent_start
.L_json_exponent_sign:
    incq %r12
.L_json_exponent_start:
    xorl %ecx, %ecx
.L_json_exponent_digits:
    cmpq %r13, %r12
    jae .L_json_exponent_end
    movb (%r12), %al
    subb $'0', %al
    cmpb $9, %al
    ja .L_json_exponent_end
    incq %r12
    incl %ecx
    jmp .L_json_exponent_digits
.L_json_exponent_end:
    testl %ecx, %ecx
    jz .L_json_leaf_bad
.L_json_leaf_good:
    movl $1, %eax
    ret
.L_json_leaf_bad:
    xorl %eax, %eax
    ret
.section .rodata
.L_true: .ascii "true"
.L_false: .ascii "false"
.L_escapes: .asciz "\"\\/bfnrt"
.section .note.GNU-stack,"",@progbits

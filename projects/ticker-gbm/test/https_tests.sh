#!/usr/bin/env bash
# Local integration tests: production network logic remains GNU assembly/OpenSSL.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
SERVER_PID=
WRITER_PID=
cleanup() {
    [[ -z "$SERVER_PID" ]] || kill "$SERVER_PID" 2>/dev/null || true
    [[ -z "$WRITER_PID" ]] || kill "$WRITER_PID" 2>/dev/null || true
    rm -rf "$WORK"
}
trap cleanup EXIT
cd "$WORK"
PORT=$(shuf -i 20000-50000 -n 1)
# Change only the TCP destination in a temporary test build. The authenticated
# hostname, HTTP Host, SNI, and all validation code stay identical to production.
sed "s/host:        .asciz \"query2.finance.yahoo.com:443\"/host:        .asciz \"127.0.0.1:$PORT\"/" "$ROOT/x86_64/fetch-ticker.s" > fetch.s
as --64 fetch.s -o fetch.o
ld -m elf_x86_64 -dynamic-linker /lib64/ld-linux-x86-64.so.2 fetch.o -lc -lssl -lcrypto -o fetch
as --64 "$ROOT/test/https_io_shim.s" -o shim.o
ld -shared shim.o -ldl -lcrypto -o shim.so
openssl req -x509 -newkey rsa:2048 -nodes -subj /CN=TestCA -days 2 -keyout ca.key -out ca.pem >/dev/null 2>&1
openssl req -new -newkey rsa:2048 -nodes -subj /CN=query2.finance.yahoo.com -keyout leaf.key -out leaf.csr >/dev/null 2>&1
printf 'subjectAltName=DNS:query2.finance.yahoo.com\nextendedKeyUsage=serverAuth\n' > good.ext
printf 'subjectAltName=DNS:wrong.example\nextendedKeyUsage=serverAuth\n' > wrong.ext
for variant in good wrong; do
    openssl x509 -req -in leaf.csr -CA ca.pem -CAkey ca.key -CAcreateserial -days 1 -extfile "$variant.ext" -out "$variant.pem" >/dev/null 2>&1
done
openssl req -x509 -new -key leaf.key -subj /CN=query2.finance.yahoo.com -days 1 -addext subjectAltName=DNS:query2.finance.yahoo.com -out self.pem >/dev/null 2>&1
mkdir certs
touch index
printf '01\n' > serial
cat > ca.cnf <<EOF
[ca]
default_ca=test
[test]
database=$WORK/index
serial=$WORK/serial
new_certs_dir=$WORK/certs
certificate=$WORK/ca.pem
private_key=$WORK/ca.key
default_md=sha256
policy=policy
[policy]
commonName=supplied
[ext]
subjectAltName=DNS:query2.finance.yahoo.com
extendedKeyUsage=serverAuth
EOF
openssl ca -batch -config ca.cnf -in leaf.csr -startdate 20200101000000Z -enddate 20200102000000Z -extensions ext -out expired.pem >/dev/null 2>&1
BODY='{"chart":{"result":[{"timestamp":[1,2],"close":[10.5,null]}],"error":null}}'
printf '\001\000\000\000\000\000\000\000\000\000\000\000\000\000\045\100\002\000\000\000\000\000\000\000\000\000\000\000\000\000\045\100' > expected
# Deliberately request OpenSSL's permissive EOF option through configuration.
# The client must explicitly clear it; abrupt-close tests below must still fail.
cat > client.cnf <<'EOF'
openssl_conf=init
[init]
ssl_conf=ssl_config
[ssl_config]
system_default=defaults
[defaults]
Options=IgnoreUnexpectedEOF
EOF
PASSED=0
run_case() {
    local name=$1 outcome=$2 cert=${3:-good} mode=${4:-normal} trust=${5:-ca.pem}
    printf 'previous valid output\n' > TEST.ticker
    cp TEST.ticker previous
    : > server.log
    rm -f input
    mkfifo input
    # The default certificate has the wrong hostname: success also proves SNI
    # selected cert2, rather than merely connecting to a permissive TLS server.
    openssl s_server -quiet -accept "127.0.0.1:$PORT" -cert wrong.pem -key leaf.key \
        -cert2 "$cert.pem" -key2 leaf.key -servername query2.finance.yahoo.com \
        -servername_fatal -naccept 1 < input > server.log 2> server.err &
    SERVER_PID=$!
    (
        exec 3> input
        for ((i=0;i<200;i++)); do
            if rg -U -q '\r\n\r\n' server.log; then break; fi
            sleep 0.01
        done
        cat response >&3 || true
        if [[ $mode == abrupt ]]; then
            sleep 0.1
            kill -KILL "$SERVER_PID" 2>/dev/null || true
        fi
        exec 3>&-
    ) &
    WRITER_PID=$!
    # Allow the server to bind before the client connects.
    sleep 0.1
    local rc=0
    OPENSSL_CONF="$WORK/client.cnf" SSL_CERT_FILE="$WORK/$trust" SSL_CERT_DIR="$WORK/empty" \
        FETCH_TEST_IO="$mode" LD_PRELOAD="$WORK/shim.so" \
        timeout 8 ./fetch TEST 1d 1d > client.log 2> client.err || rc=$?
    kill "$SERVER_PID" "$WRITER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
    wait "$WRITER_PID" 2>/dev/null || true
    SERVER_PID= WRITER_PID=
    if [[ $outcome == pass ]]; then
        if [[ $rc != 0 ]] || ! cmp -s TEST.ticker expected; then
            echo "FAIL: $name (exit $rc)"; cat client.err server.err; exit 1
        fi
    else
        if [[ $rc == 0 || $rc == 124 ]] || ! cmp -s TEST.ticker previous; then
            echo "FAIL: $name (exit $rc / output preservation)"; cat client.err server.err; exit 1
        fi
    fi
    if compgen -G 'TEST.ticker.tmp.*' >/dev/null; then echo "FAIL: temporary-file leak: $name"; exit 1; fi
    echo "PASS: $name"
    PASSED=$((PASSED+1))
}
fixed() { printf 'HTTP/1.1 200 OK\r\nContent-Length: %s\r\n\r\n%s' "${#BODY}" "$BODY" > response; }
fixed
run_case 'trusted certificate, SNI, exact binary records' pass
run_case 'partial writes and retryable BIO operations' pass good partial
run_case 'hostname mismatch' fail wrong
run_case 'expired certificate' fail expired
run_case 'self-signed certificate' fail self
run_case 'untrusted CA' fail good normal self.pem
run_case 'fatal read after complete response' fail good fatal
run_case 'TCP EOF without close_notify, fixed length' fail good abrupt
printf 'HTTP/1.0 200 OK\r\n\r\n%s' "$BODY" > response
run_case 'authenticated close-delimited response' pass
run_case 'TCP EOF without close_notify, close-delimited' fail good abrupt
fixed
printf x >> response
run_case 'excess Content-Length bytes' fail
printf 'HTTP/1.1 200 OK\r\nContent-Length: %s\r\n\r\n%s' "$((${#BODY}+10))" "$BODY" > response
run_case 'short Content-Length body' fail
printf 'HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n%x\r\n%s\r\n0\r\nX-Test: complete\r\n\r\n' "${#BODY}" "$BODY" > response
run_case 'complete chunks and trailers' pass
FIRST=${BODY:0:17}
REST=${BODY:17}
printf 'HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n%x\r\n%s\r\n%x\r\n%s\r\n0\r\n\r\n' "${#FIRST}" "$FIRST" "${#REST}" "$REST" > response
run_case 'multiple chunks splitting ticker fields' pass
printf 'HTTP/1.1 200 OK\r\ncOnTeNt-LeNgTh:\t%s \t\r\nX_Custom: valid\r\n\r\n%s' "${#BODY}" "$BODY" > response
run_case 'case-insensitive headers and optional whitespace' pass
printf 'HTTP/1.1 200 OK\r\n\r\n%s' "${BODY:0:-1}" > response
run_case 'clean TLS EOF with incomplete close-delimited JSON' fail
for chunk in 'Z\r\n' '1\r\nx0\r\n\r\n' '100000000000000000000\r\n' '1;unsupported=1\r\nx\r\n0\r\n\r\n'; do
    printf 'HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n%b' "$chunk" > response
    run_case "invalid/unsupported chunk: $chunk" fail
done
for ending in '' '0\r\n' '0\r\nX-Test: incomplete\r\n' '0\r\n\r\nextra' '0\r\nContent-Length: 0\r\n\r\n'; do
    printf 'HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n%x\r\n%s\r\n%b' "${#BODY}" "$BODY" "$ending" > response
    run_case "invalid chunk termination: $ending" fail
done
for headers in \
    'Content-Length: 1\r\nContent-Length: 1' \
    'Content-Length: 1\r\nTransfer-Encoding: chunked' \
    'Transfer-Encoding: chunked\r\nContent-Length: 1' \
    'Content-Length: 1, 1' \
    'Content-Length: +1' \
    'Content-Length: 9999999999999999999999999' \
    'Transfer-Encoding: gzip, chunked' \
    'Transfer-Encoding: chunked\r\nTransfer-Encoding: chunked' \
    ' Content-Length: 1' \
    'Content-Length : 1' \
    'Content-Encoding: gzip'; do
    printf 'HTTP/1.1 200 OK\r\n%b\r\n\r\n%s' "$headers" "$BODY" > response
    run_case "ambiguous/unsupported headers: $headers" fail
done
for status in 'HTTP/1.1 2000 OK' 'HTTP/1.1 500 HTTP/1.1 200 OK' 'garbage HTTP/1.1 200 OK'; do
    printf '%s\r\nContent-Length: %s\r\n\r\n%s' "$status" "${#BODY}" "$BODY" > response
    run_case "invalid status: $status" fail
done
for invalid in \
    '{"timestamp":[1,2],"close":[10.5,null]' \
    '{"timestamp":[1,2],"close":[10.5]}' \
    '{"timestamp":[1],"close":[10.5,20]}' \
    '{"timestamp":[1,],"close":[10.5]}' \
    '{"timestamp":[18446744073709551616],"close":[1]}' \
    '{"timestamp":[1],"close":[1e999]}' \
    '{"timestamp":[1],"close":[NaN]}' \
    '{"timestamp":[1.2],"close":[1]}'; do
    printf 'HTTP/1.1 200 OK\r\nContent-Length: %s\r\n\r\n%s' "${#invalid}" "$invalid" > response
    run_case "incomplete/invalid records: $invalid" fail
done
fixed
run_case 'fsync failure preserves prior output and removes temporary file' fail good syncfail
run_case 'rename failure preserves prior output and removes temporary file' fail good renamefail
# Both pools must be bounded independently of the network buffer.
awk 'BEGIN { printf "{\"timestamp\":["; for(i=0;i<524289;i++) printf "%s1",i?",":""; printf "],\"close\":["; for(i=0;i<524289;i++) printf "%s1",i?",":""; printf "]}" }' > large.json
printf 'HTTP/1.1 200 OK\r\nContent-Length: %s\r\n\r\n' "$(wc -c < large.json)" > response
cat large.json >> response
run_case 'record pool capacity exceeded' fail
printf 'HTTP/1.1 200 OK\r\n\r\n' > response
head -c 67108864 /dev/zero | tr '\0' ' ' >> response
run_case 'network buffer capacity exceeded' fail
echo "$PASSED HTTPS security tests passed"

// USB CDC transport only; memory validation and copies use GNU as.
#include <Arduino.h>
#include <stdint.h>
#include <string.h>

extern "C" int memory_range_valid(uint32_t address, uint32_t length);
extern "C" int memory_copy_words(uint32_t address, void *dest, uint32_t length);
extern "C" bool boot_st_supported();
extern "C" void boot_arduino();
extern "C" void boot_st();

alignas(4) static uint32_t block[256];
static char line[32];
static size_t used = 0;
static bool overflow = false;

static bool hex8(const char *p, uint32_t &out) {
    out = 0;
    for (unsigned i = 0; i < 8; ++i) {
        char c = p[i];
        unsigned v;
        if (c >= '0' && c <= '9') v = c - '0';
        else if (c >= 'a' && c <= 'f') v = c - 'a' + 10;
        else if (c >= 'A' && c <= 'F') v = c - 'A' + 10;
        else return false;
        out = (out << 4) | v;
    }
    return true;
}

static uint32_t crc32_update(uint32_t crc, const uint8_t *p, size_t n) {
    while (n--) {
        crc ^= *p++;
        for (unsigned bit = 0; bit < 8; ++bit)
            crc = (crc >> 1) ^ ((crc & 1) ? 0xedb88320u : 0u);
    }
    return crc;
}

static bool send_all(const uint8_t *p, size_t n) {
    unsigned long last = millis();
    while (n) {
        if (!Serial) return false;
        size_t k = Serial.write(p, n);
        if (k) {
            p += k;
            n -= k;
            last = millis();
        } else {
            if (millis() - last >= 3000) return false;
            delay(1);
        }
    }
    return true;
}

static void handle() {
    if (!strcmp(line, "PING")) {
        Serial.println("GIGA-MEMDUMP/1");
        return;
    }
    if (!strcmp(line, "CAPS")) {
        Serial.println("BOOT ARDUINO ST");
        return;
    }
    if (!strcmp(line, "BOOT ARDUINO")) {
        Serial.println("OK BOOT ARDUINO");
        delay(150);
        boot_arduino();
        return;
    }
    if (!strcmp(line, "BOOT ST")) {
        if (!boot_st_supported()) {
            Serial.println("ERR boot state");
            return;
        }
        Serial.println("OK BOOT ST");
        boot_st();
        return;
    }
    uint32_t address, length;
    if (strlen(line) != 22 || strncmp(line, "DUMP ", 5) ||
        line[13] != ' ' || !hex8(line + 5, address) || !hex8(line + 14, length)) {
        Serial.println("ERR command");
        return;
    }
    if (!memory_range_valid(address, length)) {
        Serial.println("ERR range");
        return;
    }
    Serial.println("OK");
    uint32_t crc = 0xffffffffu;
    while (length) {
        uint32_t n = length > sizeof(block) ? sizeof(block) : length;
        if (memory_copy_words(address, block, n)) return;
        const uint8_t *p = reinterpret_cast<const uint8_t *>(block);
        crc = crc32_update(crc, p, n);
        if (!send_all(p, n)) return;
        address += n;
        length -= n;
    }
    crc ^= 0xffffffffu;
    uint8_t footer[4] = {uint8_t(crc), uint8_t(crc >> 8),
                         uint8_t(crc >> 16), uint8_t(crc >> 24)};
    send_all(footer, sizeof(footer));
}

void setup() {
    Serial.begin(115200);
}

void loop() {
    while (Serial.available()) {
        int c = Serial.read();
        if (c == '\r') continue;
        if (c == '\n') {
            if (overflow) Serial.println("ERR command");
            else {
                line[used] = '\0';
                handle();
            }
            used = 0;
            overflow = false;
        } else if (c >= 32 && c <= 126 && used < sizeof(line) - 1 && !overflow) {
            line[used++] = char(c);
        } else {
            overflow = true;
        }
    }
    delay(1);
}

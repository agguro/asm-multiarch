// SPDX-License-Identifier: Apache-2.0
// M7 USB-A keyboard probe. Transport: Arduino USBHostGiga.
// Mapping: independent ARM GNU-as routine (azerty.S).
#include <Arduino.h>
#include <USBHostGiga.h>
#include <string.h>

extern "C" uint32_t azerty_decode(uint32_t usage, uint32_t modifiers, uint32_t caps);
extern "C" ApplicationTypeDef Appli_state;

Keyboard keyboard;
static uint8_t previous[6] = {};
static bool caps = false;
static uint32_t line[95];
static size_t length = 0;

static void put_unicode(uint32_t cp) {
    if (cp < 0x80) {
        Serial.write((uint8_t)cp);
    } else if (cp < 0x800) {
        Serial.write((uint8_t)(0xc0 | (cp >> 6)));
        Serial.write((uint8_t)(0x80 | (cp & 0x3f)));
    } else {
        Serial.write((uint8_t)(0xe0 | (cp >> 12)));
        Serial.write((uint8_t)(0x80 | ((cp >> 6) & 0x3f)));
        Serial.write((uint8_t)(0x80 | (cp & 0x3f)));
    }
}

static void on_key(uint8_t usage, uint8_t modifiers) {
    if (usage == 0x39) {             // Caps Lock, local state
        caps = !caps;
        Serial.print("Caps Lock: ");
        Serial.println(caps ? "ON" : "OFF");
        return;
    }
    const uint32_t cp = azerty_decode(usage, modifiers, caps);
    Serial.print("HID 0x");
    Serial.print(usage, HEX);
    Serial.print(" modifiers 0x");
    Serial.print(modifiers, HEX);
    Serial.print(" -> U+");
    Serial.print(cp, HEX);
    if (cp >= 32) {
        Serial.print(" [");
        put_unicode(cp);
        Serial.print("]");
    }
    Serial.println();
    switch (cp) {
        case 0:
            return;
        case 8:
            if (length) --length;
            return;
        case 27:
            length = 0;
            return;
        case 10:
            Serial.print("INPUT: ");
            for (size_t i = 0; i < length; ++i) put_unicode(line[i]);
            Serial.println();
            length = 0;
            return;
        default:
            if (length < sizeof(line)/sizeof(line[0])) line[length++] = cp;
            else Serial.println("Line full; Enter or Escape.");
    }
}

static void process_report(const HID_KEYBD_Info_TypeDef &report) {
    const uint8_t mod =
        (report.lctrl ? 1 : 0) | (report.lshift ? 2 : 0) |
        (report.lalt ? 4 : 0) | (report.lgui ? 8 : 0) |
        (report.rctrl ? 16 : 0) | (report.rshift ? 32 : 0) |
        (report.ralt ? 64 : 0) | (report.rgui ? 128 : 0);
    // Ignore rollover/error reports without losing the previous state.
    for (uint8_t key : report.keys) if (key >= 1 && key <= 3) return;
    // A report describes currently held keys, not individual keystrokes.
    // Deliver only newly pressed keys, including simultaneous keys.
    for (size_t i = 0; i < sizeof(report.keys); ++i) {
        const uint8_t key = report.keys[i];
        if (!key || memchr(previous, key, sizeof(previous)) ||
            memchr(report.keys, key, i)) continue;
        on_key(key, mod);
    }
    memcpy(previous, report.keys, sizeof(previous));
}

void setup() {
    Serial.begin(115200);
    pinMode(PA_15, OUTPUT);
    keyboard.begin();              // USB-A host starts independently of laptop
}

void loop() {
    static bool was_serial = false;
    const bool serial_ready = (bool)Serial;
    if (serial_ready && !was_serial) {
        Serial.println("GIGA USB-A keyboard probe - Belgian AZERTY");
        Serial.println("Press keys; Enter prints the assembled input line.");
    }
    was_serial = serial_ready;
    if (Appli_state == APPLICATION_DISCONNECT || Appli_state == APPLICATION_IDLE) {
        memset(previous, 0, sizeof(previous));
    }
    while (keyboard.available()) {
        auto report = keyboard.read();
        process_report(report);
    }
    delay(1);
}

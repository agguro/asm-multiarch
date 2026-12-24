// Board-specific Wire/GPIO ABI adapter. GT911 protocol and graphics are GNU-as.
#include <Arduino.h>
#include <Wire.h>
#include "pinDefinitions.h"
#include <stdint.h>

static constexpr uint8_t address = 0x5d;

extern "C" void touch_bus_init() {
    Serial.begin(115200);
    Wire1.begin();
    Wire1.setClock(400000);
    const int irq = PinNameToIndex(PI_1);
    const int rst = PinNameToIndex(PI_2);
    // GT911 reset and select 7-bit I2C address 0x5d (INT low).
    delay(300);
    pinMode(rst, OUTPUT);
    pinMode(irq, OUTPUT);
    digitalWrite(rst, LOW);
    digitalWrite(irq, LOW);
    delay(11);
    delayMicroseconds(110);
    digitalWrite(rst, HIGH);
    delay(6);
    digitalWrite(irq, LOW);
    delay(51);
    pinMode(irq, INPUT);
}

extern "C" int touch_read(uint32_t reg, uint8_t *dst, uint32_t length) {
    if (!length || length > 8) return 0;
    Wire1.beginTransmission(address);
    Wire1.write(uint8_t(reg >> 8));
    Wire1.write(uint8_t(reg));
    if (Wire1.endTransmission() != 0) return 0;
    if (Wire1.requestFrom(address, size_t(length)) != length) {
        while (Wire1.available()) Wire1.read();
        return 0;
    }
    for (uint32_t i = 0; i < length; ++i) {
        int value = Wire1.read();
        if (value < 0) return 0;
        dst[i] = uint8_t(value);
    }
    return 1;
}

// Only runtime status acknowledgement is written; never modify configuration.
extern "C" int touch_clear_status() {
    Wire1.beginTransmission(address);
    Wire1.write(uint8_t(0x81));
    Wire1.write(uint8_t(0x4e));
    Wire1.write(uint8_t(0));
    return Wire1.endTransmission() == 0;
}

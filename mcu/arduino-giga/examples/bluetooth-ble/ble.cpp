// ABI adapter for ArduinoBLE 1.4.1. Application and display are GNU-as.
#include <Arduino.h>
#include <ArduinoBLE.h>
#include <stdint.h>
#include <string.h>

static BLEService service("c67b0001-4bf8-4a56-8b12-7b6f93b87747");
static BLECharacteristic message("c67b0002-4bf8-4a56-8b12-7b6f93b87747",
                                 BLERead | BLEWrite, 20);
static BLECharacteristic ack("c67b0003-4bf8-4a56-8b12-7b6f93b87747",
                             BLERead, 4, true);

extern "C" int ble_begin(char *address) {
    Serial.begin(115200);
    if (!BLE.begin()) return 0;
    String addr = BLE.address();
    memset(address, 0, 20);
    strncpy(address, addr.c_str(), 19);
    BLE.setLocalName("GIGA-AS");
    BLE.setDeviceName("GIGA-AS");
    service.addCharacteristic(message);
    service.addCharacteristic(ack);
    BLE.addService(service);
    BLE.setAdvertisedService(service);
    const uint8_t zero[4] = {};
    ack.writeValue(zero, 4);
    return BLE.advertise();
}

// Return 0=no write, 1..21=length+1 (including empty write).
extern "C" int ble_poll(uint8_t *buffer) {
    BLE.poll();
    if (!message.written()) return 0;
    int length = message.valueLength();
    if (length < 0 || length > 20) return 0;
    if (length) memcpy(buffer, message.value(), length);
    return length + 1;
}

// ArduinoBLE resumes advertising after a central disconnects.
extern "C" int ble_link() {
    return BLE.connected() ? 1 : 0;
}

extern "C" void ble_ack(uint32_t count) {
    const uint8_t value[4] = {
        uint8_t(count), uint8_t(count >> 8),
        uint8_t(count >> 16), uint8_t(count >> 24)
    };
    ack.writeValue(value, 4);
}

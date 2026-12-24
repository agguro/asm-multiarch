// Minimal ABI adapter to Arduino Mbed GIGA 4.6.0 WiFi.
// Scheduling, mailbox, numeric formatting and graphics are GNU-as.
#include <Arduino.h>
#include <WiFi.h>
#include <stddef.h>
#include <stdint.h>
#include "wifi-config.h"

struct WifiSample {
    uint32_t ip;
    int32_t rssi;
    uint32_t raw;
};
static_assert(sizeof(WifiSample) == 12, "sample ABI");
static_assert(offsetof(WifiSample, rssi) == 4, "RSSI offset");
static_assert(offsetof(WifiSample, raw) == 8, "status offset");

extern "C" const char *wifi_ssid() {
    return wifi_ssid_config;
}

extern "C" void wifi_init() {
    Serial.begin(115200); // upstream radio firmware diagnostics, if needed
    WiFi.setTimeout(15000);
}

extern "C" void wifi_begin() {
    // Mbed begin() treats IS_CONNECTED as a disconnect; explicitly reset
    // the interface before a retry. Specify WPA/WPA2 instead of scanning.
    if (WiFi.status() != WL_IDLE_STATUS) WiFi.disconnect();
    WiFi.begin(wifi_ssid_config, wifi_pass_config, ENC_TYPE_CCMP);
}

extern "C" int wifi_sample(WifiSample *s) {
    s->ip = 0;
    s->rssi = 0;
    s->raw = WiFi.status();
    if (s->raw != WL_CONNECTED) return 0;
    IPAddress ip = WiFi.localIP();
    for (unsigned i = 0; i < 4; ++i)
        s->ip |= uint32_t(ip[i]) << (8 * i);
    s->rssi = WiFi.RSSI();
    return s->ip ? 1 : 2;
}

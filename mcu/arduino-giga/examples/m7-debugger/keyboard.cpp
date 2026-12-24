// Minimal C++ ABI bridge to the existing Arduino USBHostGiga library.
// Application control, HID usage handling and graphics remain GNU-as.
#include <Arduino.h>
#include <USBHostGiga.h>

extern "C" ApplicationTypeDef Appli_state;
extern "C" void debug_key_report(const uint8_t *);
extern "C" void debug_key_reset();

static Keyboard keyboard;

extern "C" void debug_keyboard_begin() {
    pinMode(PA_15, OUTPUT);
    keyboard.begin();
}

extern "C" void debug_keyboard_poll() {
    if (Appli_state == APPLICATION_DISCONNECT || Appli_state == APPLICATION_IDLE)
        debug_key_reset();
    while (keyboard.available()) {
        auto report = keyboard.read();
        debug_key_report(report.keys);
    }
    delay(1);
}

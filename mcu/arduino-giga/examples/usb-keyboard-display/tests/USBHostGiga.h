#pragma once
#include <stdint.h>
enum ApplicationTypeDef {APPLICATION_IDLE,APPLICATION_START,APPLICATION_READY,APPLICATION_DISCONNECT};
struct HID_KEYBD_Info_TypeDef {
    uint8_t state,lctrl,lshift,lalt,lgui,rctrl,rshift,ralt,rgui,keys[6];
};
struct Keyboard {
    void begin() {}
    unsigned available() { return 0; }
    HID_KEYBD_Info_TypeDef read() { return HID_KEYBD_Info_TypeDef{}; }
};

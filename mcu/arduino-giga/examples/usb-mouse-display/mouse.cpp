// ABI bridge to the pinned USBHostGiga library.
// M7 GNU-as sign-extends the deltas; M4 GNU-as computes and draws the cursor.
#include <Arduino.h>
#include <USBHostGiga.h>
#include <stddef.h>

static_assert(offsetof(HID_MOUSE_Info_TypeDef, x) == 0, "Mouse x layout");
static_assert(offsetof(HID_MOUSE_Info_TypeDef, y) == 1, "Mouse y layout");
static_assert(offsetof(HID_MOUSE_Info_TypeDef, buttons) == 2, "Mouse buttons layout");
static_assert(offsetof(HID_MOUSE_Info_TypeDef, wheel) == 5, "Mouse wheel layout");
static_assert(sizeof(HID_MOUSE_Info_TypeDef) == 6, "Mouse report layout");

extern "C" int mouse_event(const HID_MOUSE_Info_TypeDef *);
extern "C" ApplicationTypeDef Appli_state;
static Mouse mouse;
static bool connected = false;

extern "C" void mouse_begin() {
    pinMode(PA_15, OUTPUT);
    mouse.begin();
}

extern "C" void mouse_poll() {
    if (Appli_state == APPLICATION_DISCONNECT || Appli_state == APPLICATION_IDLE) {
        if (connected) {
            connected = false;
            HID_MOUSE_Info_TypeDef released{};
            mouse_event(&released);
        }
    } else {
        while (mouse.available()) {
            auto report = mouse.read();
            connected = true;
            if (mouse_event(&report)) return;
        }
    }
    delay(1);
}

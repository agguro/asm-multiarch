#pragma once
#include <stdint.h>
#include <stddef.h>
struct TestSerial {
    void begin(unsigned) {}
    explicit operator bool() const { return false; }
    void println(const char *) {}
};
extern TestSerial Serial;
constexpr int PA_15=15, OUTPUT=1;
inline void pinMode(int,int) {}
inline void delay(unsigned) {}

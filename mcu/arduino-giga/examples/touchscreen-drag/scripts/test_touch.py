#!/usr/bin/env python3
"""Host contract tests for the drag state model and Wire adapter."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SIZE = 64


class Drag:
    def __init__(self):
        self.x, self.y = 24, 208
        self.mode = 0

    def step(self, contacts, x=0, y=0):
        if contacts is None:  # no new report
            return False
        if contacts == 0:
            self.mode = 0
            return False
        if contacts != 1:
            self.mode = 2
            return False
        if self.mode == 2:
            return False
        if self.mode == 0:
            self.dx, self.dy = x-self.x, y-self.y
            self.mode = 1 if 0 <= self.dx < SIZE and 0 <= self.dy < SIZE else 2
            return False
        new = (max(0,min(800-SIZE,x-self.dx)), max(0,min(480-SIZE,y-self.dy)))
        changed = new != (self.x,self.y)
        self.x,self.y = new
        return changed


def map_point(x, y, original):
    point = (x,y) if original else (y,479-x)
    return point if 0 <= point[0] < 800 and 0 <= point[1] < 480 else None


class Tests(unittest.TestCase):
    def test_drag_release_and_recapture(self):
        d = Drag()
        self.assertFalse(d.step(1,30,220))
        self.assertTrue(d.step(1,130,320))
        self.assertEqual((d.x,d.y),(124,308))
        self.assertFalse(d.step(0))
        self.assertEqual((d.x,d.y),(124,308))
        d.step(1,130,320)
        self.assertTrue(d.step(1,140,330))
        self.assertEqual((d.x,d.y),(134,318))

    def test_outside_touch(self):
        d = Drag()
        d.step(1,100,100)
        self.assertFalse(d.step(1,30,220))
        self.assertEqual((d.x,d.y),(24,208))
        d.step(0)
        d.step(1,30,220)
        self.assertTrue(d.step(1,40,230))

    def test_edges(self):
        d = Drag()
        d.step(1,87,271)
        d.step(1,0,0)
        self.assertEqual((d.x,d.y),(0,0))
        d.step(0)
        d.step(1,0,0)
        d.step(1,799,479)
        self.assertEqual((d.x,d.y),(736,416))

    def test_no_report_and_multi_touch(self):
        d = Drag()
        d.step(1,30,220)
        d.step(None)
        self.assertTrue(d.step(1,40,230))
        d.step(2)
        self.assertFalse(d.step(1,300,300))
        self.assertEqual((d.x,d.y),(34,218))

    def test_coordinate_variants(self):
        for x,y in [(0,0),(799,0),(0,479),(799,479),(200,300)]:
            self.assertEqual(map_point(x,y,True),(x,y))
            self.assertEqual(map_point(479-y,x,False),(x,y))
        self.assertIsNone(map_point(480,0,False))
        self.assertIsNone(map_point(800,0,True))

    @unittest.skipUnless(shutil.which("g++"), "host compiler not installed")
    def test_wire_bridge(self):
        # Exercise the actual C++ bridge against fake Wire and Arduino GPIO.
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            (p/"Arduino.h").write_text("""
#pragma once
#include <stdint.h>
enum { OUTPUT, INPUT, LOW=0, HIGH=1, PI_1=1, PI_2=2 };
inline void delay(unsigned) {}
inline void delayMicroseconds(unsigned) {}
inline void pinMode(int,int) {}
inline void digitalWrite(int,int) {}
struct SerialMock {void begin(unsigned) {}};
extern SerialMock Serial;
""")
            (p/"pinDefinitions.h").write_text("inline int PinNameToIndex(int n){return n;}\n")
            (p/"Wire.h").write_text("""
#pragma once
#include <stdint.h>
#include <stddef.h>
#include <vector>
struct Bus {
 int addr=0, fail=0, pos=0, read_fail=0;
 std::vector<uint8_t> tx;
 void begin(){}
 void setClock(unsigned){}
 void beginTransmission(uint8_t a){addr=a;tx.clear();}
 size_t write(uint8_t v){tx.push_back(v);return 1;}
 int endTransmission(){return fail;}
 size_t requestFrom(uint8_t a,size_t n){addr=a;pos=0;return read_fail?0:n;}
 int read(){return 0x80+pos++;}
 int available(){return 0;}
};
extern Bus Wire1;
""")
            (p/"check.cpp").write_text("""
#include <cassert>
#include "Arduino.h"
#include "Wire.h"
SerialMock Serial;
Bus Wire1;
extern "C" void touch_bus_init();
extern "C" int touch_read(uint32_t,uint8_t*,uint32_t);
extern "C" int touch_clear_status();
int main(){
 uint8_t sample[8]={};
 touch_bus_init();
 assert(touch_read(0x814f,sample,8));
 assert(Wire1.addr==0x5d && Wire1.tx.size()==2);
 assert(Wire1.tx[0]==0x81 && Wire1.tx[1]==0x4f);
 assert(sample[0]==0x80 && sample[7]==0x87);
 assert(!touch_read(0x814f,sample,9));
 Wire1.fail=1;
 assert(!touch_read(0x814e,sample,1));
 Wire1.fail=0; Wire1.read_fail=1;
 assert(!touch_read(0x814e,sample,1));
 assert(touch_clear_status());
 assert(Wire1.tx.size()==3 && Wire1.tx[0]==0x81 && Wire1.tx[1]==0x4e && Wire1.tx[2]==0);
}
""")
            exe=p/"check"
            subprocess.run(["g++","-std=c++11","-Wall","-Wextra","-Werror",
                            "-I",str(p),str(ROOT/"touch.cpp"),str(p/"check.cpp"),
                            "-o",str(exe)],check=True)
            subprocess.run([str(exe)],check=True)


if __name__ == "__main__":
    unittest.main(verbosity=2)

#!/usr/bin/env python3
"""Host regression tests for credentials, packet ABI and status formatting."""
import os
from pathlib import Path
import random
import shutil
import stat
import subprocess
import tempfile
import unittest

from configure import header, write_config
from check_ram import allocated, validate
from relocate_draw import relocate

ROOT = Path(__file__).resolve().parents[1]


def unsigned(value):
    out = []
    while True:
        value, digit = divmod(value, 10)
        out.append(chr(48 + digit))
        if not value:
            return "".join(reversed(out))


def ip_text(packed):
    return ".".join(unsigned((packed >> i) & 255) for i in (0, 8, 16, 24))


def retry_due(now, deadline):
    return ((now - deadline) & 0xffffffff) < 0x80000000


class Tests(unittest.TestCase):
    def test_format_model(self):
        rng = random.Random(747)
        for value in [0, 1, 255, 0xffffffff] + [rng.randrange(2**32) for _ in range(1000)]:
            self.assertEqual(unsigned(value), str(value))
            self.assertEqual(ip_text(value), ".".join(map(str, value.to_bytes(4, "little"))))

    def test_retry_wrap(self):
        self.assertFalse(retry_due(0xfffffff0, 0x20))
        self.assertFalse(retry_due(0x1f, 0x20))
        self.assertTrue(retry_due(0x20, 0x20))
        self.assertTrue(retry_due(0x21, 0x20))

    def test_config_escaping(self):
        h = header('A"\\é', 'pass"\\word')
        self.assertIn(r'\x41\x22\x5c\xc3\xa9', h)
        self.assertIn(r'\x70\x61\x73\x73\x22\x5c\x77\x6f\x72\x64', h)
        self.assertIn("wifi_ssid_config[33]", h)
        for ssid, pw in [("", "password"), ("a"*33, "password"),
                         ("abc", "short"), ("abc", "é"*8)]:
            with self.assertRaises(ValueError):
                header(ssid, pw)

    def test_config_permissions(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "config" / "wifi-config.h"
            write_config(p, header("Test", "testpass123"))
            self.assertEqual(stat.S_IMODE(p.stat().st_mode), 0o600)
            self.assertEqual(stat.S_IMODE(p.parent.stat().st_mode), 0o700)
            self.assertIn("wifi_pass_config", p.read_text())

    def test_sram4_guard(self):
        # Actual D2 extent reported by the owner; unrelated PDM lies above
        # our SRAM4 allocation and is allowed. A touching boundary is safe.
        dump = """  7 .lwip_sec 00047e93 30000000 30000000 00000000 2**0
                  ALLOC
  8 .pdm_section 00000400 3800fc00 3800fc00 00000000 2**0
                  ALLOC
  9 .debug_info 00001000 38000000 38000000 00000000 2**0
                  CONTENTS, DEBUGGING
"""
        m7 = allocated(dump)
        m4 = [(".text",0x08100000,0x08101200),
              (".bss",0x38000500,0x38000540)]
        validate(m7, m4, "38000400 A __OPENAMP_region_start__", 0x38004000)
        for bad in [(".overlap",0x38000000,0x38000010),
                    (".overlap",0x37fffff0,0x38000001)]:
            with self.assertRaises(ValueError):
                validate(m7+[bad],m4,"",0x38004000)
        with self.assertRaises(ValueError):
            validate(m7,m4,"08050000 T OPENAMP_init",0x38004000)
        with self.assertRaises(ValueError):
            validate(m7,m4,"",0x30048000)
        with self.assertRaises(ValueError):
            validate(m7,m4+[(".bss",0x38003000,0x38003004)],"",0x38004000)

    def test_relocated_rasterizer(self):
        source = ".equ DRAW_MAILBOX, 0x30044000\n.equ DRAW_FB, 4\n"
        patched = relocate(source,(ROOT/"include/wifi.inc").read_text())
        self.assertIn(".equ DRAW_MAILBOX, 0x38000000", patched)
        self.assertIn(".equ DRAW_FB, 4", patched)
        with self.assertRaises(ValueError):
            relocate("bad",(ROOT/"include/wifi.inc").read_text())

    @unittest.skipUnless(shutil.which("g++"), "host g++ not installed")
    def test_cpp_bridge(self):
        # Compile and exercise the real ABI bridge against an Arduino API mock.
        with tempfile.TemporaryDirectory() as d:
            p = Path(d)
            (p / "Arduino.h").write_text("""
#pragma once
#include <stdint.h>
struct TestSerial { void begin(unsigned) {} };
extern TestSerial Serial;
""")
            (p / "WiFi.h").write_text("""
#pragma once
#include <stdint.h>
enum {WL_IDLE_STATUS=0, WL_CONNECTED=3, WL_DISCONNECTED=6, ENC_TYPE_CCMP=4};
struct IPAddress { uint8_t bytes[4]; uint8_t operator[](unsigned i) {return bytes[i];} };
struct Mock {
    unsigned state=0, disconnects=0, begins=0, timeout=0;
    IPAddress ip{{0,0,0,0}};
    int status(){return state;}
    int disconnect(){++disconnects;state=WL_DISCONNECTED;return state;}
    int begin(const char*,const char*,int){++begins;state=WL_CONNECTED;return state;}
    void setTimeout(unsigned t){timeout=t;}
    IPAddress localIP(){return ip;}
    int RSSI(){return -47;}
};
extern Mock WiFi;
""")
            (p / "wifi-config.h").write_text(header("Test", "testpass123"))
            (p / "check.cpp").write_text("""
#include <cassert>
#include <cstring>
#include "Arduino.h"
#include "WiFi.h"
TestSerial Serial;
Mock WiFi;
struct WifiSample {uint32_t ip; int32_t rssi; uint32_t raw;};
extern "C" const char* wifi_ssid();
extern "C" void wifi_init();
extern "C" void wifi_begin();
extern "C" int wifi_sample(WifiSample*);
int main(){
  WifiSample s{};
  assert(strcmp(wifi_ssid(),"Test")==0);
  wifi_init(); assert(WiFi.timeout==15000);
  assert(wifi_sample(&s)==0 && s.ip==0);
  wifi_begin(); assert(WiFi.begins==1 && WiFi.disconnects==0);
  assert(wifi_sample(&s)==2 && s.ip==0 && s.rssi==-47);
  WiFi.ip={{192,168,1,42}};
  assert(wifi_sample(&s)==1 && s.ip==0x2a01a8c0 && s.raw==3);
  assert(s.rssi==-47);
  WiFi.state=WL_DISCONNECTED;
  assert(wifi_sample(&s)==0 && s.ip==0 && s.rssi==0);
  wifi_begin(); assert(WiFi.begins==2 && WiFi.disconnects==1);
}
""")
            exe = p / "test"
            subprocess.run(["g++", "-std=c++11", "-Wall", "-Wextra", "-Werror",
                            "-I", str(p), str(ROOT / "wifi.cpp"), str(p / "check.cpp"),
                            "-o", str(exe)], check=True)
            subprocess.run([str(exe)], check=True)


if __name__ == "__main__":
    unittest.main(verbosity=2)

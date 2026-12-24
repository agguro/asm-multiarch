#!/usr/bin/env python3
"""Host-side cursor geometry and staged HID dispatch regression tests."""
import random
import unittest
from prepare_mouse_lib import patch_callback, patch_wheel

WIDTH, HEIGHT = 800, 480


def signed(value):
    return value - 256 if value >= 128 else value


def move(x, y, dx, dy):
    return (max(0, min(WIDTH - 1, x + signed(dx))),
            max(0, min(HEIGHT - 1, y + signed(dy))))


def pixels(x, y, radius=10):
    return {(px, py)
            for py in range(y - radius, y + radius + 1)
            for px in range(x - radius, x + radius + 1)
            if (abs(px - x) <= 1 or abs(py - y) <= 1)
            and 0 <= px < WIDTH and 0 <= py < HEIGHT}


def native(p, width):
    x, y = p
    return y * width + x if width == 800 else x * width + 479 - y


def resize(radius, delta):
    return min(20, max(2, radius + 2 * signed(delta)))


def rectangle(x, y, w, h):
    return {(px, py) for py in range(y, y+h) for px in range(x, x+w)}


def menu_position(x, y):
    return min(x + 12, 800 - 92), min(y + 12, 480 - 38)


class Canvas:
    """Reference model of save-under overlay order, not ARM execution."""
    def __init__(self, width):
        self.width = width
        self.frame = {}
        self.radius = 10
        self.position = (400, 240)
        self.cursor = {}
        self.menu = {}
        self.buttons = 0
        self.show_cursor()

    def save(self, points):
        return {native(p, self.width): self.frame.get(native(p, self.width), 0)
                for p in points}

    def restore(self, saved):
        for addr, value in saved.items():
            if value:
                self.frame[addr] = value
            else:
                self.frame.pop(addr, None)

    def paint(self, points, colour):
        self.frame.update({native(p, self.width): colour for p in points})

    def show_cursor(self):
        x, y = self.position
        r = self.radius
        bounds = rectangle(max(0,x-r), max(0,y-r),
                           min(799,x+r)-max(0,x-r)+1,
                           min(479,y+r)-max(0,y-r)+1)
        self.cursor = self.save(bounds)
        self.paint(pixels(x, y, r), 0xffff)

    def event(self, dx=0, dy=0, wheel=0, buttons=0):
        self.restore(self.cursor)
        self.position = move(*self.position, dx, dy)
        self.radius = resize(self.radius, wheel)
        clear = bool(buttons & 4 and not self.buttons & 4)
        if self.menu and (not buttons & 2 or clear):
            self.restore(self.menu)
            self.menu = {}
        if clear:
            self.frame.clear()
        elif buttons & 1 and not buttons & 6:
            self.paint(pixels(*self.position, self.radius), 0x07e0)
        if buttons & 2 and not self.menu:
            points = rectangle(*menu_position(*self.position), 92, 38)
            self.menu = self.save(points)
            self.paint(points, 0x2108)
        self.buttons = buttons
        self.show_cursor()

    def permanent(self):
        frame = self.frame.copy()
        self.restore(self.cursor)
        self.restore(self.menu)
        result = self.frame.copy()
        self.frame = frame
        return result


class MouseTests(unittest.TestCase):
    def test_signed_report(self):
        for byte in range(256):
            self.assertEqual(signed(byte), int.from_bytes(bytes([byte]), 'little', signed=True))

    def test_clipping(self):
        self.assertEqual(move(0, 0, 128, 255), (0, 0))
        self.assertEqual(move(799, 479, 127, 1), (799, 479))
        self.assertEqual(move(400, 240, 255, 128), (399, 112))
        self.assertEqual(len(pixels(400, 240)), 117)
        for x in (0, 1, 10, 400, 789, 798, 799):
            for y in (0, 1, 10, 240, 469, 478, 479):
                p = pixels(x, y)
                self.assertIn((x, y), p)
                for width in (480, 800):
                    native_pixels = {native(point, width) for point in p}
                    self.assertEqual(len(native_pixels), len(p))
                    self.assertTrue(all(0 <= i < 384000 for i in native_pixels))

    def test_zoom_bounds(self):
        self.assertEqual(resize(10, 1), 12)
        self.assertEqual(resize(10, 255), 8)
        self.assertEqual(resize(10, 127), 20)
        self.assertEqual(resize(10, 128), 2)
        for radius in range(2,21):
            self.assertEqual(len(pixels(400,240,radius)), 6*(2*radius+1)-9)

    def test_stamp_drag_and_menu_restore(self):
        for width in (480, 800):
            c = Canvas(width)
            c.event(buttons=1)
            c.event(dx=20, buttons=1)
            c.event()
            expected = {native(p,width): 0x07e0 for p in
                        pixels(400,240) | pixels(420,240)}
            self.assertEqual(c.permanent(), expected)
            # Anchor menu over the ink, then move cursor across it.
            c.event(dx=216, dy=236)
            c.event(buttons=2)
            self.assertTrue(c.menu)
            c.event(dx=20, dy=20, buttons=2)
            c.event(wheel=4, buttons=2)
            c.event()
            self.assertFalse(c.menu)
            self.assertEqual(c.permanent(), expected)
            c.event(buttons=4)
            self.assertEqual(c.permanent(), {})
            c.event()
            self.assertEqual(c.permanent(), {})

    def test_menu_clear_and_edges(self):
        for width in (480, 800):
            c = Canvas(width)
            c.position = (400,240)
            for _ in range(5):
                c.event(dx=127,dy=127,buttons=1)
            self.assertEqual(c.position, (799,479))
            c.event(buttons=2)
            self.assertEqual(menu_position(*c.position), (708,442))
            c.event(buttons=6)
            self.assertTrue(c.menu)
            c.event(buttons=2)
            c.event()
            self.assertEqual(c.permanent(), {})
            self.assertTrue(all(0 <= addr < 384000 for addr in c.frame))

    def test_overlay_address_steps(self):
        # Match the ARM overlay's starting address and signed strides.
        for width in (480,800):
            for x,y in ((0,0),(708,442),(799,479),(1,3)):
                start = native((x,y), width)*2
                sx,sy = (960,-2) if width == 480 else (2,1600)
                for dy in range(min(38,480-y)):
                    for dx in range(min(92,800-x)):
                        self.assertEqual(start+dx*sx+dy*sy,
                                         2*native((x+dx,y+dy),width))

    def test_wheel_patch(self):
        h = "uint8_t              buttons[3];"
        d = "  mouse_info.buttons[2] = 0U;\n    /*Decode report */"
        header, decoder = patch_wheel(h,d)
        self.assertIn("int8_t               wheel;", header)
        self.assertIn("USBH_LL_GetLastXferSize(phost, HID_Handle->InPipe) >= 4U", decoder)
        self.assertIn("mouse_report_data)[3]", decoder)
        with self.assertRaises(ValueError):
            patch_wheel("",d)

    def test_dispatch_patch(self):
        original = '''extern "C" void USBH_HID_EventCallback(USBH_HandleTypeDef *phost) {
    auto kbd_evt = USBH_HID_GetKeybdInfo(phost);
    auto mouse_evt = USBH_HID_GetMouseInfo(phost);
}
'''
        result = patch_callback(original)
        self.assertEqual(result.count("USBH_HID_GetMouseInfo(phost)"), 1)
        self.assertEqual(result.count("USBH_HID_GetKeybdInfo(phost)"), 1)
        self.assertLess(result.index("if (type == HID_MOUSE)"),
                        result.index("USBH_HID_GetMouseInfo(phost)"))
        self.assertLess(result.index("else if (type == HID_KEYBOARD)"),
                        result.index("USBH_HID_GetKeybdInfo(phost)"))
        with self.assertRaises(ValueError):
            patch_callback("unrecognized upstream source")


if __name__ == "__main__":
    unittest.main(verbosity=2)

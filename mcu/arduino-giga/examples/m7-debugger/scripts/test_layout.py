#!/usr/bin/env python3
"""Check snapshot ABI, expected monitor geometry and reference patterns."""
import pathlib
import re
import struct
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
CONST = {k: int(v, 0) for k, v in re.findall(
    r"^\.equ\s+(\w+),\s*(0x[0-9a-fA-F]+|\d+)",
    (ROOT / "include/debug.inc").read_text(), re.M)}

class LayoutTest(unittest.TestCase):
    def test_mailbox(self):
        c = CONST
        self.assertEqual(c["DEBUG_MAILBOX"], 0x30044000)
        self.assertEqual([c[k] for k in ("DEBUG_SEQ", "DEBUG_ACK", "DEBUG_DATA")], [32, 64, 96])
        self.assertLessEqual(c["DEBUG_WORDS"] * 4, c["DEBUG_BYTES"])
        self.assertLessEqual(c["DEBUG_DATA"] + c["DEBUG_BYTES"], 0x500)
        names = "SP LR PC XPSR MSP PSP CONTROL PRIMASK BASEPRI FAULTMASK".split()
        self.assertEqual([c["DEBUG_" + n] for n in names], list(range(13, 23)))

    def test_saved_frame(self):
        # STMDB r0-r12,lr plus eight metadata words; model the saved stack.
        regs = [0x42] + [n * 0x11111111 for n in range(1, 13)]
        lr, sp = 0x08041235, 0x2407ffc0
        pc = (lr & ~1) - 8
        metadata = [0x61000000, 0x24080000, sp, 2, 0, 0, 0, sp]
        frame = struct.pack("<22I", *(metadata + regs + [lr]))
        data = (list(struct.unpack_from("<13I", frame, 32)) +
                [struct.unpack_from("<I", frame, 28)[0],
                 struct.unpack_from("<I", frame, 84)[0], pc] +
                list(struct.unpack_from("<7I", frame)))
        self.assertEqual(len(data), CONST["DEBUG_WORDS"])
        self.assertEqual(data[:13], regs)
        self.assertEqual(data[13:17], [sp, lr, pc, 0x61000000])
        self.assertEqual(data[17:], metadata[1:7])
        self.assertEqual([f"{v:08X}" for v in data[:3]],
                         ["00000042", "11111111", "22222222"])

    def test_keyboard_state(self):
        paused = False
        held = 0
        pending = 0

        def report(*keys):
            nonlocal paused, held, pending
            if any(1 <= k <= 3 for k in keys):
                return paused
            new = 0
            for key in keys:
                new |= {0x3e: 1, 0x3f: 2, 0x2c: 4, 0x43: 8}.get(key, 0)
            edge = new & ~held
            held = new
            if edge & 2:
                paused, pending = True, 0
            elif edge & 1:
                paused, pending = False, 0
            elif edge & 4:
                paused, pending = not paused, 0
            elif edge & 8 and paused:
                pending = min(pending + 1, CONST["DEBUG_STEP_MAX"])
            return paused

        self.assertFalse(report(0x43))
        self.assertEqual(pending, 0)
        report()
        self.assertTrue(report(0x3f))    # F6
        self.assertTrue(report(0x3f))    # held: no duplicate action
        report()
        self.assertTrue(report(0x43))    # F10 queues exactly once
        self.assertTrue(report(0x43))
        self.assertEqual(pending, 1)
        self.assertTrue(report(1))       # rollover: don't forget held key
        self.assertTrue(report(0x43))
        self.assertEqual(pending, 1)
        report()
        report(0x43)
        self.assertEqual(pending, 2)
        report()
        self.assertFalse(report(0x3e))   # F5 cancels queue
        self.assertEqual(pending, 0)
        report()
        self.assertTrue(report(0x2c))
        self.assertTrue(report(0x2c))
        report()
        self.assertFalse(report(0x2c))
        report()
        self.assertTrue(report(0x3e, 0x3f, 0x2c, 0x43))
        self.assertEqual(pending, 0)     # pause priority
        self.assertEqual(CONST["DEBUG_STATE"], 36)
        self.assertEqual(CONST["DEBUG_STATE"] // 32, CONST["DEBUG_SEQ"] // 32)

    def test_step_model(self):
        # Paused scheduler: no step when ACK is stale; one instruction
        # and one sequence on each accepted queued action. This models
        # the policy, not the execution of the ARM code.
        seq = ack = phase = r0 = 0
        pending = 4
        changes = (1, 2, -1, 1)
        for expected in [1, 3, 2, 3]:
            self.assertEqual(seq, ack)
            self.assertGreater(pending, 0)
            pending -= 1
            r0 = (r0 + changes[phase]) & 0xffffffff
            phase = (phase + 1) & 3
            seq += 1
            self.assertEqual(r0, expected)
            self.assertNotEqual(seq, ack)     # further steps must wait
            ack = seq
        self.assertEqual((seq, pending, phase, r0), (4, 0, 0, 3))

    def test_display(self):
        rects = []
        for i in range(24):
            x = 24 if i < 12 else 424
            y = 62 + 30*(i % 12)
            scale = CONST["DEBUG_SCALE"]
            self.assertEqual(scale, 2)
            rect = (x, y, x + 9*6*scale + 8*6*scale - 1, y + 7*scale - 1)
            self.assertLess(rect[2], 800)
            self.assertLess(rect[3], 438)
            for x0, y0, x1, y1 in rects:
                self.assertTrue(rect[0] > x1 or rect[2] < x0 or rect[1] > y1 or rect[3] < y0)
            rects.append(rect)

if __name__ == "__main__":
    unittest.main()

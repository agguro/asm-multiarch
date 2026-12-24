import importlib.util
import pathlib
import sys
import tempfile
import types
import unittest
from unittest.mock import MagicMock, patch

SCRIPT = pathlib.Path(__file__).resolve().parents[3] / "reversing/download-roms.py"
spec = importlib.util.spec_from_file_location("download_roms", SCRIPT)
roms = importlib.util.module_from_spec(spec)
spec.loader.exec_module(roms)

def listing(vid, path="3-7", serial="test"):
    return f'Found DFU: [{vid}] path="{path}", alt=0, serial="{serial}"\n'

class BootTests(unittest.TestCase):
    def command(self, mode, responses):
        serial = MagicMock()
        conn = serial.Serial.return_value.__enter__.return_value
        conn.readline.side_effect = responses
        with patch.dict(sys.modules, {"serial": serial}), patch.object(roms.time, "sleep"):
            result = roms.boot_command("/dev/ttyACM0", mode)
        return result, [x.args[0] for x in conn.write.call_args_list]

    def test_explicit_commands(self):
        for mode in ("ARDUINO", "ST"):
            command = f"BOOT {mode}".encode()
            result, writes = self.command(mode, [b"GIGA-MEMDUMP/1\r\n",
                b"BOOT ARDUINO ST\r\n", b"OK " + command + b"\r\n"])
            self.assertTrue(result)
            self.assertEqual(writes, [b"PING\n", b"CAPS\n", command + b"\n"])

    def test_legacy(self):
        result, writes = self.command("ST", [b"GIGA-MEMDUMP/1\n", b"ERR command\n"])
        self.assertFalse(result)
        self.assertEqual(writes, [b"PING\n", b"CAPS\n"])

    def test_reject_wrong_firmware(self):
        with self.assertRaises(RuntimeError):
            self.command("ST", [b"other\n"])

    def test_reject_failed_ack(self):
        with self.assertRaises(RuntimeError):
            self.command("ST", [b"GIGA-MEMDUMP/1\n", b"BOOT ARDUINO ST\n", b"ERR boot state\n"])

    def test_select_same_usb_path(self):
        devices = listing("0483:df11", "3-8", "other") + listing("0483:df11")
        self.assertEqual(roms.select_dfu(devices, "0483:df11", usb_path="3-7")[:2], ("test", "3-7"))
        with self.assertRaises(RuntimeError):
            roms.select_dfu(devices, "0483:df11")

    def test_arduino_to_st(self):
        args = types.SimpleNamespace(device="/dev/nonexistent-giga",
            dfu_serial=None, arduino_serial=None, manual_factory=False, dfu_timeout=20)
        st = listing("0483:df11")
        match = roms.select_dfu(st, "0483:df11")
        with tempfile.TemporaryDirectory() as d, \
             patch.object(roms, "listing_dfu", return_value=listing("2341:0366")), \
             patch.object(roms, "leave_arduino", return_value="/dev/ttyACM1") as leave, \
             patch.object(roms, "runtime_usb_path", return_value="3-7"), \
             patch.object(roms, "boot_command", return_value=True) as boot, \
             patch.object(roms, "wait_dfu", return_value=(st, match)) as wait:
            self.assertEqual(roms.ensure_factory_dfu(args, pathlib.Path(d), "3-7"), match)
            leave.assert_called_once_with("test", "3-7", 20)
            boot.assert_called_once_with("/dev/ttyACM1", "ST")
            wait.assert_called_once_with("0483:df11", None, "3-7", 20)

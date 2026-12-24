"""Verify direct Xlib drawing and keyboard exit on two private screens."""
import ctypes as c
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

if len(sys.argv) == 4:
    binary = Path(sys.argv[1]).resolve()
    with tempfile.TemporaryDirectory() as home:
        env = dict(QEMU=sys.argv[2], SYSROOT=sys.argv[3], HOME=home, PATH="/usr/bin:/bin", LD_BIND_NOW="1")
        run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=home, env=env, capture_output=True, timeout=4)
        assert run.returncode == 1 and not run.stdout and not run.stderr
        args = "-noreset -screen 0 640x480x24 -screen 1 800x600x24"
        sys.exit(subprocess.call(["xvfb-run", "-a", "-s", args, sys.executable, "-E",
                                  Path(__file__).resolve(), binary, "--worker"], env=env, cwd=home))

if sys.argv[2:] != ["--worker"] or not os.environ.get("XAUTHORITY", "").startswith("/tmp/xvfb-run."):
    sys.exit("Use make gui-test")

x = c.CDLL("libX11.so.6")
x.XOpenDisplay.restype = x.XGetImage.restype = c.c_void_p
x.XGetPixel.restype = c.c_ulong


def pixels(display, window):
    image = c.c_void_p(x.XGetImage(display, window, 0, 0, 100, 100, c.c_ulong(-1), 2))
    assert image.value
    try:
        return {(u, v) for u in range(100) for v in range(100) if x.XGetPixel(image, u, v) == 0}
    finally:
        x.XDestroyImage(image)


def verify(display, child, screen):
    def tool(*args):
        return subprocess.check_output(["xdotool", *args], text=True, timeout=2).strip()

    wid = tool("search", "--sync", "--onlyvisible", "--screen", str(screen), "--name", "^X11 Hello$")
    window = c.c_ulong(int(wid))
    geometry = dict(line.split("=") for line in tool("getwindowgeometry", "--shell", wid).splitlines())
    assert geometry["WIDTH"] == geometry["HEIGHT"] == "100", geometry
    time.sleep(0.1)
    first = pixels(display, window)
    square = {(u, v) for u in range(20, 30) for v in range(20, 30)}
    assert square <= first
    ink = first - square
    assert len(ink) > 60 and all(10 <= u < 90 and 38 <= v < 55 for u, v in ink)
    # First clear without an Expose, then request one and require a full redraw.
    x.XClearArea(display, window, 0, 0, 100, 100, 0)
    assert not pixels(display, window)
    x.XClearArea(display, window, 0, 0, 100, 100, 1)
    x.XFlush(display)
    for _ in range(20):
        time.sleep(0.03)
        if pixels(display, window) == first:
            break
    else:
        raise AssertionError("Expose did not restore the original drawing")
    tool("windowfocus", wid, "key", "space")
    out, err = child.communicate(timeout=4)
    assert child.returncode == 0 and not out and not err, (child.returncode, out, err)


for screen in (0, 1):
    env = dict(os.environ, DISPLAY=f"{os.environ['DISPLAY']}.{screen}")
    display = c.c_void_p(x.XOpenDisplay(env["DISPLAY"].encode()))
    assert display.value and x.XDefaultScreen(display) == screen
    try:
        with subprocess.Popen([env["QEMU"], "-L", env["SYSROOT"], sys.argv[1]], env=env, stdin=subprocess.DEVNULL,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as child:
            try:
                verify(display, child, screen)
            finally:
                if child.poll() is None:
                    child.kill()
    finally:
        x.XCloseDisplay(display)

"""Private xvfb-run helper. Send the WM close protocol to our own child."""
import ctypes as c
import os
import select
import subprocess
import sys
import tempfile
import time
from pathlib import Path

# Only the wrapper inherits the caller's environment. Supply a new home,
# X authority and display to the worker before loading Xlib.
if len(sys.argv) == 4:
    emulator, sysroot = sys.argv[2:]
    sysroot = str(Path(sysroot).resolve())
    binary = Path(sys.argv[1]).resolve()
    with tempfile.TemporaryDirectory() as home:
        env = dict(HOME=home, XDG_RUNTIME_DIR=home, GDK_BACKEND="x11",
                   NO_AT_BRIDGE="1", GSETTINGS_BACKEND="memory", PATH="/usr/bin:/bin",
                   TARGET_QEMU=emulator, TARGET_ROOT=sysroot, LD_BIND_NOW="1", G_DEBUG="fatal-warnings", GDK_SCALE="1")
        # Exercise the initialization failure before Xvfb supplies DISPLAY.
        application = binary.name in ("gtk3-window", "window", "window-stripped")
        if binary.name != "isatty" and not application:
            run = subprocess.run([emulator, "-L", sysroot, binary], stdin=subprocess.DEVNULL, env=env, cwd=home,
                                 capture_output=True, timeout=5)
            assert run.returncode == 1 and not run.stdout and not run.stderr
        bus = ["dbus-run-session", "--"] if application else []
        sys.exit(subprocess.call([*bus, "xvfb-run", "-a", "-e", "/dev/stderr", sys.executable,
                                  "-E", Path(__file__).resolve(), binary, "--worker"],
                                 cwd="/", env=env))

# Title, client dimensions and centering policy on the private X display.
windows = {
    "gtktable": ("GtkTable", (250, 180), False),
    "gtkvbox": ("GtkVBox", (230, 250), True),
    "gtkseparators": ("GtkSeparators", (200, 100), True),
    "gtkmarkuplabel": ("GtkMarkupLabel", (500, 300), True),
    "gtkstatusbar": ("GtkStatusbar", (280, 150), True),
    "gtkiconview": ("Linux Distributions Grid", (600, 400), True),
    "statusbar": ("menu", (250, 200), True),
    "disconncallback": ("Disconnect", (250, 150), True),
    "entersignal": ("enter signal", (230, 150), True),
    "move-event": ("(Simple|left: .*)", (500, 300), True),
    "eventssignals": ("GtkButton", (230, 150), True),
    "timer": ("timer inactive", (250, 150), True),
    "simplemenu": ("simple menu", (250, 200), True),
    "imagemenu": ("menu", (250, 200), True),
    "toolbar": ("toolbar", (250, 200), True),
    "undoredo": ("Undo/Redo Toolbar", (250, 200), True),
    "msgdialogs": ("Message dialogs", (220, 150), True),
    "colorselection": ("Color Selection Dialog", (500, 200), True),
    "fontselection": ("Font Selection Dialog", (500, 200), True),
    "dragndrop": ("Drag and Drop", (230, 150), True),
    "aboutbox": ("About box example", (220, 150), True),
    "aboutbox-archive": ("click on the window", (220, 150), True),
    "windows": ("Windows", (300, 250), True),
    "gtkframe": ("GtkFrame", (500, 400), True),
    "gtkalignment": ("GtkAlignment", (300, 250), True),
    "gtkfixed": ("gtkfixed", (290, 200), True),
    "isatty": ("isatty from GUI", None, False),
    "simplewindow": ("A simple window", None, False),
    "centeredwindow": ("A centered window", (230, 150), True),
    "gtkbutton": ("GtkButton", (500, 300), True),
    "gtkcheckbutton": ("GtkCheckButton", (500, 300), True),
    "gtkcombobox": ("GtkComboBox", (500, 300), True),
    "gtkentry": ("GtkEntry", (400, 150), True),
    "inc-dec": ("increase - decrease", (250, 150), True),
    "applicationicon": ("window with application icon", (230, 150), True),
    "appiconmemory": ("window with application icon", (230, 150), True),
    "appiconmem": ("agguro", (230, 150), True),
}
for name in ("gtk3-window", "window", "window-stripped"):
    windows[name] = ("Window", (200, 200), False)

program = Path(sys.argv[1]).name
title, dimensions, centered = windows[program]
embedded_icons = {"aboutbox", "aboutbox-archive",
                  "gtkiconview", "gtkstatusbar", "gtkmarkuplabel",
                  "gtkseparators", "gtkframe", "gtkbutton", "gtkcheckbutton", "gtkcombobox", "gtkentry",
                  "appiconmem", "appiconmemory"}
preview_regions = {"windows": (20, 35, 155),
                   "aboutbox": (60, 55, 100), "aboutbox-archive": (60, 55, 100),
                   "fontselection": (100, 105, 300),
                   "colorselection": (100, 105, 300),
                   "undoredo": (5, 6, 82),
                   "entersignal": (155, 90, 40),
                   "statusbar": (0, 160, 200),
                   "gtkiconview": (0, 15, 1100),
                   "gtkstatusbar": (0, 110, 260),
                   "gtkentry": (80, 66, 240), "gtkcombobox": (45, 105, 240),
                   "inc-dec": (185, 50, 55)}

if sys.argv[2:] != ["--worker"]:
    sys.exit("Run through make gui-test")
if not os.environ.get("XAUTHORITY", "").startswith("/tmp/xvfb-run."):
    sys.exit("Run through make gui-test with xvfb-run")


class ClientMessage(c.Structure):
    _fields_ = [("type", c.c_int), ("serial", c.c_ulong), ("sent", c.c_int),
                ("display", c.c_void_p), ("window", c.c_ulong),
                ("message_type", c.c_ulong), ("format", c.c_int),
                ("data", c.c_long * 5)]


class Event(c.Union):
    _fields_ = [("message", ClientMessage), ("pad", c.c_long * 24)]


x = c.CDLL("libX11.so.6")
x.XOpenDisplay.restype = c.c_void_p
display = c.c_void_p(x.XOpenDisplay(None))
assert display.value
x.XInternAtom.restype = c.c_ulong


def check_center_image(window):
    """Match opaque pixels in the GtkImage against the window's ARGB icon."""
    atom = x.XInternAtom(display, b"_NET_WM_ICON", 0)
    actual_type, count, remaining = c.c_ulong(), c.c_ulong(), c.c_ulong()
    bits = c.c_int()
    data = c.POINTER(c.c_ulong)()
    assert x.XGetWindowProperty(display, c.c_ulong(window), atom, 0, 2048, 0, 0,
                                c.byref(actual_type), c.byref(bits), c.byref(count),
                                c.byref(remaining), c.byref(data)) == 0
    try:
        assert bits.value == 32 and count.value >= 2 + 40 * 39
        assert data[:2] == [40, 39]
        pixels = [(i % 40, i // 40, color & 0xffffff)
                  for i, color in enumerate(data[2:2 + 40 * 39]) if color >> 24 & 255 == 255]
    finally:
        x.XFree(data)
    assert len({color for _, _, color in pixels}) > 8
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    for _ in range(20):
        # GTK may round the half-pixel vertical centering offset either way.
        image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), 95, 55, 40, 40,
                                       c.c_ulong(-1), 2))
        assert image.value
        try:
            if any(all(x.XGetPixel(image, u, v + dy) == color for u, v, color in pixels)
                   for dy in (0, 1)):
                return
        finally:
            x.XDestroyImage(image)
        time.sleep(0.03)
    raise AssertionError("centered image does not match the window icon")


def check_geometry(window):
    if dimensions is None:
        return
    geometry = subprocess.check_output(
        ["xdotool", "getwindowgeometry", "--shell", str(window)], text=True, timeout=1)
    fields = dict(line.split("=") for line in geometry.splitlines())
    actual = int(fields["WIDTH"]), int(fields["HEIGHT"])
    if program in ("gtkframe", "gtkseparators", "msgdialogs"):
        # Label requisitions depend on font metrics.
        assert actual[0] >= dimensions[0] and actual[1] >= dimensions[1], fields
    else:
        assert actual == dimensions, fields
    if centered:
        size = subprocess.check_output(["xdotool", "getdisplaygeometry"], text=True, timeout=1)
        width, height = map(int, size.split())
        assert abs(2 * int(fields["X"]) + actual[0] - width) <= 1, fields
        assert abs(2 * int(fields["Y"]) + actual[1] - height) <= 1, fields
    return actual


def check_preview(window, pid):
    """Observe only the result label, excluding the input controls."""
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    left, top, width = preview_regions[program]

    def snapshot():
        image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), left, top, width, 40,
                                       c.c_ulong(-1), 2))
        assert image.value
        try:
            return tuple(x.XGetPixel(image, u, v) for v in range(40) for u in range(width))
        finally:
            x.XDestroyImage(image)

    def send(*args):
        subprocess.run(["xdotool", *args], check=True, timeout=1)
        time.sleep(0.1)

    if program == "windows":
        send("windowfocus", str(window), "mousemove", "--window", str(window), "70", "60",
             "click", "1")
        before = snapshot()
        send("type", "Read only")
        assert snapshot() == before and len(set(before)) == 1
        return

    if program in ("aboutbox", "aboutbox-archive"):
        archive = program == "aboutbox-archive"
        send("windowfocus", str(window))
        assert (len(set(snapshot())) == 1) == archive
        ids = []
        caption = "About  this example" if archive else "About About this example"
        for _ in range(2):
            send("mousemove", "--window", str(window), "110", "75", "click", "1")
            dialog = subprocess.check_output(
                ["xdotool", "search", "--sync", "--onlyvisible", "--all", "--pid",
                 str(pid), "--name", f"^{caption}$"], text=True, timeout=1).strip()
            ids.append(dialog)
            prop = subprocess.check_output(["xprop", "-id", dialog, "WM_TRANSIENT_FOR"],
                                           text=True, timeout=1)
            assert hex(window) in prop, prop
            send("windowfocus", dialog, "key", "Escape")
            time.sleep(0.25)
            visible = subprocess.run(["xdotool", "search", "--onlyvisible", "--name",
                                      f"^{caption}$"], capture_output=True, timeout=5)
            assert visible.returncode == 1 and not visible.stderr
        assert (ids[0] == ids[1]) == archive, ids
        return

    if program == "fontselection":
        send("windowfocus", str(window))
        original = snapshot()
        for response in ("cancel", "apply", "ok"):
            send("mousemove", "--window", str(window), "22", "25", "click", "1")
            dialog = subprocess.check_output(
                ["xdotool", "search", "--sync", "--onlyvisible", "--all", "--pid",
                 str(pid), "--name", "^Select Font$"], text=True, timeout=1).strip()
            send("windowfocus", dialog)
            send("key", "Home" if response == "ok" else "End")
            if response == "apply":
                geometry = subprocess.check_output(
                    ["xdotool", "getwindowgeometry", "--shell", dialog], text=True, timeout=1)
                fields = dict(line.split("=") for line in geometry.splitlines())
                send("mousemove", "--window", dialog, str(int(fields["WIDTH"]) - 145),
                     str(int(fields["HEIGHT"]) - 28), "click", "1")
                wait_for_title(dialog, "Select Font")
            send("key", "Return" if response == "ok" else "Escape")
            time.sleep(0.3)
            visible = subprocess.run(["xdotool", "search", "--onlyvisible", "--name",
                                      "^Select Font$"], capture_output=True, timeout=5)
            assert visible.returncode == 1 and not visible.stderr, response
            if response == "cancel":
                assert snapshot() == original
            elif response == "apply":
                applied = snapshot()
                assert applied != original
            else:
                assert snapshot() != applied
        return

    if program == "colorselection":
        send("windowfocus", str(window))
        original = snapshot()
        for accept in (False, True):
            send("mousemove", "--window", str(window), "22", "25", "click", "1")
            dialog = subprocess.check_output(
                ["xdotool", "search", "--sync", "--onlyvisible", "--all", "--pid",
                 str(pid), "--name", "^Select Color$"], text=True, timeout=1).strip()
            send("windowfocus", dialog)
            send("mousemove", "--window", dialog, "105", "93", "click", "1")
            send("key", "Return" if accept else "Escape")
            time.sleep(0.3)
            visible = subprocess.run(["xdotool", "search", "--onlyvisible", "--name",
                                      "^Select Color$"], capture_output=True, timeout=5)
            assert visible.returncode == 1 and not visible.stderr
            if accept:
                changed = snapshot()
                assert changed != original
                assert sum((pixel >> 16 & 255) > (pixel & 255) + 30 for pixel in changed) > 40
            else:
                assert snapshot() == original
        return

    if program == "undoredo":
        def tools():
            send("mousemove", "--window", str(window), "180", "160")
            time.sleep(0.25)
            return snapshot()

        send("windowfocus", str(window))
        enabled = tools()
        for button_x, count, disabled in ((25, 2, "undo"), (25, 1, "undo"),
                                          (65, 1, None), (65, 4, "redo"),
                                          (65, 1, "redo"), (25, 1, None)):
            send("mousemove", "--window", str(window), str(button_x), "25",
                 "click", "--repeat", str(count), "1")
            state = tools()
            changed = {i % width for i, (a, b) in enumerate(zip(enabled, state)) if a != b}
            if disabled is None:
                assert not changed, changed
            elif disabled == "undo":
                assert changed and max(changed) < 42, changed
            else:
                assert changed and min(changed) > 36, changed
        return

    if program == "entersignal":
        original = None
        for pointer_x in (200, 80, 200, 80, 200):
            send("mousemove", "--window", str(window), str(pointer_x), "65")
            time.sleep(0.25)
            colors = set(snapshot())
            if pointer_x == 80:
                assert colors == {0xff0000}, colors
            else:
                assert len(colors) == 1 and 0xff0000 not in colors
                if original is None:
                    original = colors
                assert colors == original
        return

    if program == "statusbar":
        send("windowfocus", str(window))
        visible = snapshot()
        assert len(set(visible)) > 1
        for show in (False, True):
            send("mousemove", "--window", str(window), "22", "15", "click", "1")
            send("key", "Down", "Return")
            if show:
                assert snapshot() == visible
            else:
                assert len(set(snapshot())) == 1
        return

    if program == "gtkiconview":
        # Make room for all four captions in one keyboard navigation row.
        send("windowmove", "--sync", str(window), "0", "0")
        send("windowsize", "--sync", str(window), "1100", "400")
        send("windowfocus", str(window), "mousemove", "--window", str(window), "950", "300")
        states = []
        for key in ("Home", "Right", "Right", "Right", "Home"):
            send("key", key)
            time.sleep(0.3)
            states.append(snapshot())
        assert len(set(states[:4])) == 4 and states[0] == states[-1]
        return

    if program == "gtkstatusbar":
        send("windowfocus", str(window))
        blank = snapshot()
        states = []
        for button_x in (70, 170, 70):
            send("mousemove", "--window", str(window), str(button_x), "66", "click", "1")
            states.append(snapshot())
        assert len({blank, *states}) == 3 and states[0] == states[2]
        # APPLY produces a longer message than OK.
        assert sum(a != b for a, b in zip(blank, states[1])) > sum(
            a != b for a, b in zip(blank, states[0]))
        return

    if program == "inc-dec":
        send("windowfocus", str(window))
        zero = snapshot()
        states = []
        for y in (37, 97, 97, 37):
            send("mousemove", "--window", str(window), "90", str(y), "click", "1")
            states.append(snapshot())
        assert states[1] == states[3] == zero
        assert len({zero, states[0], states[2]}) == 3
        return

    if program == "gtkcombobox":
        send("windowfocus", str(window))
        placeholder = snapshot()
        seen = []
        for key in ["Home"] + ["Down"] * 5:
            send("key", key)
            seen.append(snapshot())
        assert len(set([placeholder] + seen)) == 7
        send("key", "Home")
        assert snapshot() == seen[0]
        return

    send("windowfocus", str(window), "mousemove", "--window", str(window), "150", "30",
         "click", "1")
    initial = snapshot()
    send("type", "Test")
    first = snapshot()
    send("type", "123")
    second = snapshot()
    assert len({initial, first, second}) == 3
    send("key", "BackSpace", "BackSpace", "BackSpace")
    assert snapshot() == first
    send("key", "ctrl+a", "BackSpace")
    assert len(set(snapshot())) == 1


def check_markup(window):
    """Track both underlines as the label recenters after a resize."""
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    for width, height in (dimensions, (600, 360)):
        if (width, height) != dimensions:
            subprocess.run(["xdotool", "windowsize", "--sync", str(window), str(width), str(height)],
                           check=True, timeout=1)
        time.sleep(0.2)
        image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), 0, 0, width, height,
                                       c.c_ulong(-1), 2))
        assert image.value
        try:
            bg = x.XGetPixel(image, 0, 0)
            rules = []
            for v in range(height):
                row = bytes(x.XGetPixel(image, u, v) != bg for u in range(width))
                if b"\x01" * 90 in row:
                    assert abs(row.index(1) + row.rindex(1) + 1 - width) < 10
                    rules.append((v - height // 2, row.count(1)))
        finally:
            x.XDestroyImage(image)
        assert rules and rules[-1][0] - rules[0][0] > 20, rules
        assert rules[-1][1] > rules[0][1] * 1.5, rules
        if (width, height) == dimensions:
            original = rules
        else:
            assert rules == original, (original, rules)


def check_separator(window, size):
    """Find a continuous inset rule with text above and below it."""
    width, height = size
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    time.sleep(0.2)
    image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), 0, 0, width, height,
                                   c.c_ulong(-1), 2))
    assert image.value
    try:
        bg = x.XGetPixel(image, 5, 5)
        rows = [sum(x.XGetPixel(image, u, v) != bg for u in range(width))
                for v in range(height)]
    finally:
        x.XDestroyImage(image)
    rules = [v for v, count in enumerate(rows) if count == width - 40]
    assert rules, (size, max(rows))
    assert sum(rows[:rules[0] - 10]) > 200
    assert sum(rows[rules[-1] + 11:]) > 200
    assert not any(rows[rules[0] - 10:rules[0]] + rows[rules[-1] + 1:rules[-1] + 11])


def check_buttons(window, positions, width=80, height=35):
    """Press each button at its expected center and verify a local redraw."""
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    for left, top in positions:
        def button_pixels():
            image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), left, top, width, height,
                                           c.c_ulong(-1), 2))
            assert image.value
            try:
                return tuple(x.XGetPixel(image, u, v) for u in range(width) for v in range(height))
            finally:
                x.XDestroyImage(image)

        subprocess.run(["xdotool", "mousemove", "--window", str(window),
                        str(left + width // 2), str(top + height // 2)], check=True, timeout=1)
        time.sleep(0.35)
        before = button_pixels()
        try:
            subprocess.run(["xdotool", "mousedown", "1"], check=True, timeout=1)
            time.sleep(0.25)
            pressed = button_pixels()
            assert pressed != before, (left, top)
        finally:
            subprocess.run(["xdotool", "mouseup", "1"], check=True, timeout=1)
        time.sleep(0.35)
        assert button_pixels() != pressed, (left, top)


def check_frames(window, initial):
    """Check that all four captions move with the homogeneous table."""
    x.XGetImage.restype = c.c_void_p
    x.XGetPixel.restype = c.c_ulong
    larger = (initial[0] + 160, initial[1] + 100)
    for width, height in (initial, larger):
        if (width, height) == larger:
            subprocess.run(["xdotool", "windowsize", "--sync", str(window), str(width), str(height)],
                           check=True, timeout=1)
        time.sleep(0.15)
        image = c.c_void_p(x.XGetImage(display, c.c_ulong(window), 0, 0, width, height,
                                       c.c_ulong(-1), 2))
        assert image.value
        try:
            for row in (1, 2):
                for col in (1, 2):
                    left = col * (width + 10) // 4
                    top = row * (height + 10) // 4
                    colors = {x.XGetPixel(image, left + u, top + v)
                              for u in range(65) for v in range(20)}
                    assert len(colors) > 10, (width, height, row, col)
        finally:
            x.XDestroyImage(image)


def click_for_title(window, left, top, wanted):
    subprocess.run(["xdotool", "mousemove", "--window", str(window), str(left), str(top),
                    "click", "1"], check=True, timeout=1)
    wait_for_title(window, wanted)


def wait_for_title(window, wanted):
    for _ in range(20):
        actual = subprocess.check_output(
            ["xdotool", "getwindowname", str(window)], text=True, timeout=1)
        if actual.rstrip("\n") == wanted:
            return
        time.sleep(0.03)
    raise AssertionError((actual, wanted))


try:
    actions = ("click", "close") if program == "gtkbutton" else ("close",)
    if program == "windows":
        actions = ("close", "sidebar")
    if program in ("applicationicon", "inc-dec", "statusbar", "simplemenu", "imagemenu", "toolbar", "undoredo"):
        actions = ("default", "missing", "invalid") if program == "applicationicon" else ("default",)
        if program == "simplemenu":
            actions = ("default", "menu")
        if program == "imagemenu":
            actions = ("default", "mnemonic", "accelerator")
        if program in ("toolbar", "undoredo"):
            actions = ("default", "tool")
        root = Path(os.environ["HOME"])
        work = root / "example"
        work.mkdir()
        target = root / "gtk3/resources/pictures/logo.png"
        target.parent.mkdir(parents=True)
        source = Path(__file__).resolve().parents[2] / "examples/gui/gtk3/resources/pictures/logo.png"
        target.write_bytes(source.read_bytes())
        (work / "invalid.png").write_bytes(b"invalid")
    else:
        work = os.environ["HOME"]
    for action in actions:
        command = [os.environ["TARGET_QEMU"], "-L", os.environ["TARGET_ROOT"], sys.argv[1]]
        expected = b""
        if action in ("missing", "invalid"):
            command.append(action + ".png")
            expected = f"{action}.png not found or failed to load as icon.\n".encode()
        with subprocess.Popen(command, cwd=work, stdin=subprocess.DEVNULL,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as child:
            try:
                window = int(subprocess.check_output(
                    ["xdotool", "search", "--sync", "--onlyvisible", "--all",
                     "--pid", str(child.pid), "--name", f"^{title}$"], timeout=10))
                initial = check_geometry(window)
                if program == "msgdialogs":
                    for index, caption in enumerate(("Information", "Warning", "Question", "Error")):
                        u = initial[0] * (1 + 2 * (index % 2)) // 4
                        v = 35 + 42 * (index // 2)  # GTK_FILL without GTK_EXPAND
                        subprocess.run(["xdotool", "mousemove", "--window", str(window), str(u),
                                        str(v), "click", "1"], check=True, timeout=1)
                        dialog = subprocess.check_output(
                            ["xdotool", "search", "--sync", "--onlyvisible", "--all", "--pid",
                             str(child.pid), "--name", f"^{caption}$"], text=True, timeout=1).strip()
                        subprocess.run(["xdotool", "windowfocus", dialog, "key", "Escape"],
                                       check=True, timeout=1)
                        for _ in range(20):
                            visible = subprocess.run(["xdotool", "search", "--onlyvisible", "--name",
                                                      f"^{caption}$"], capture_output=True, timeout=5)
                            if visible.returncode == 1 and not visible.stderr:
                                break
                            time.sleep(0.03)
                        else:
                            raise AssertionError(caption)
                if program == "dragndrop":
                    def position():
                        raw = subprocess.check_output(
                            ["xdotool", "getwindowgeometry", "--shell", str(window)],
                            text=True, timeout=1)
                        fields = dict(line.split("=") for line in raw.splitlines())
                        return int(fields["X"]), int(fields["Y"])

                    for button, delta in (("3", (0, 0)), ("1", (70, 45))):
                        start = position()
                        try:
                            subprocess.run(["xdotool", "mousemove", "--window", str(window),
                                            "65", "45", "mousedown", button, "sleep", "0.15",
                                            "mousemove_relative", "70", "45", "sleep", "0.15"],
                                           check=True, timeout=1)
                        finally:
                            subprocess.run(["xdotool", "mouseup", button], check=True, timeout=1)
                        time.sleep(0.1)
                        end = position()
                        assert (end[0] - start[0], end[1] - start[1]) == delta, (start, end)
                if program == "move-event":
                    for action_name, a, b, wanted in (
                            ("windowmove", 45, 70, "left: 45, top: 70, width: 500, height: 300"),
                            ("windowsize", 420, 265, "left: 45, top: 70, width: 420, height: 265"),
                            ("windowmove", 93, 18, "left: 93, top: 18, width: 420, height: 265")):
                        subprocess.run(["xdotool", action_name, "--sync", str(window), str(a), str(b)],
                                       check=True, timeout=1)
                        wait_for_title(window, wanted)
                if program == "gtkframe":
                    check_frames(window, initial)
                if program == "gtkmarkuplabel":
                    check_markup(window)
                if program == "gtkseparators":
                    check_separator(window, initial)
                if program == "gtktable":
                    check_buttons(window, ((10, 10), (190, 10), (10, 138), (190, 138)), 48, 30)
                if program == "gtkfixed":
                    check_buttons(window, ((150, 50), (15, 15), (100, 100)))
                if program == "gtkalignment":
                    # Probe both button centers, then repeat after growing the window.
                    check_buttons(window, ((140, 205), (215, 205)))
                    subprocess.run(["xdotool", "windowsize", "--sync", str(window), "400", "300"],
                                   check=True, timeout=1)
                    check_buttons(window, ((240, 255), (315, 255)))
                if program in ("appiconmemory", "applicationicon"):
                    wm_class = subprocess.check_output(
                        ["xprop", "-id", str(window), "WM_CLASS"], text=True, timeout=1)
                    assert f'"{program}", "{program}"' in wm_class, wm_class
                if program in embedded_icons or action == "default":
                    icon = subprocess.check_output(
                        ["xprop", "-id", str(window), "_NET_WM_ICON"], text=True, timeout=1)
                    assert "40 x 39" in icon, icon[:150]
                if program in ("appiconmem", "appiconmemory"):
                    check_center_image(window)
                if program in preview_regions and action != "tool":
                    check_preview(window, child.pid)
                if program == "timer":
                    for count in (2, 1):
                        assert not select.select([child.stdout], [], [], 1.2)[0]
                        click_for_title(window, 140, 62, "timer active")
                        for _ in range(count):
                            assert select.select([child.stdout], [], [], 1.6)[0]
                            assert os.read(child.stdout.fileno(), 256) == b"timer active\n"
                        click_for_title(window, 140, 62, title)
                if program == "eventssignals":
                    subprocess.run(["xdotool", "windowfocus", str(window), "mousemove", "--window",
                                    str(window), "90", "67", "click", "1", "key", "space"],
                                   check=True, timeout=1)
                    expected = b"Clicked\n" * 2
                if program == "disconncallback":
                    for index in range(5):
                        for left in ([70] if index == 0 else [140, 70]):
                            subprocess.run(["xdotool", "mousemove", "--window", str(window),
                                            str(left), "62", "click", "1"], check=True, timeout=1)
                        ready = select.select([child.stdout], [], [], 0.3)[0]
                        if index % 2:
                            assert not ready
                        else:
                            assert ready and os.read(child.stdout.fileno(), 256) == b"Clicked\n"
                if program == "gtkcheckbutton":
                    for wanted in ("", title):
                        click_for_title(window, 60, 60, wanted)
                if program == "gtkvbox":
                    for row, wanted in enumerate(("Settings", "Accounts", "Loans", "Cash", "Debts")):
                        click_for_title(window, 115, 29 + 48 * row, wanted)
                if action == "sidebar":
                    subprocess.run(["xdotool", "mousemove", "--window", str(window), "240", "96",
                                    "click", "1"], check=True, timeout=1)
                elif action == "tool":
                    arrows = ["Right"] * (3 if program == "toolbar" else 2)
                    subprocess.run(["xdotool", "windowfocus", str(window), "key", "Home",
                                    *arrows, "space"], check=True, timeout=1)
                elif action in ("mnemonic", "accelerator"):
                    keys = ["alt+f", "End", "Return"] if action == "mnemonic" else ["ctrl+q"]
                    subprocess.run(["xdotool", "windowfocus", str(window), "key", "--delay", "80",
                                    *keys], check=True, timeout=2)
                elif action == "menu":
                    subprocess.run(["xdotool", "mousemove", "--window", str(window), "22", "15",
                                    "click", "1", "key", "Down", "Return"], check=True, timeout=1)
                elif action == "click":
                    subprocess.run(["xdotool", "mousemove", "--window", str(window), "90", "67",
                                    "click", "1"], check=True, timeout=1)
                else:
                    event = Event()
                    event.message.type = 33  # ClientMessage
                    event.message.window = window
                    event.message.message_type = x.XInternAtom(display, b"WM_PROTOCOLS", 0)
                    event.message.format = 32
                    event.message.data[0] = x.XInternAtom(display, b"WM_DELETE_WINDOW", 0)
                    assert x.XSendEvent(display, c.c_ulong(window), 0, c.c_long(0), c.byref(event))
                    x.XFlush(display)
                out, err = child.communicate(timeout=2)
                assert child.returncode == 0 and out == expected and not err, (child.returncode, out, err)
            except subprocess.TimeoutExpired:
                if child.poll() is not None:
                    raise AssertionError((action, child.returncode, child.communicate()))
                raise
            finally:
                if child.poll() is None:
                    child.kill()
finally:
    x.XCloseDisplay(display)

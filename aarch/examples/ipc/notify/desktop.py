"""Receive libnotify calls on a private session bus and display them in Xvfb."""
from pathlib import Path
import subprocess
import sys
import tempfile
import time

binary = Path(sys.argv[1]).resolve()
if len(sys.argv) == 4:
    with tempfile.TemporaryDirectory() as home:
        env = dict(HOME=home, XDG_RUNTIME_DIR=home, GDK_BACKEND="x11",
                   NO_AT_BRIDGE="1", GSETTINGS_BACKEND="memory", PATH="/usr/bin:/bin")
        sys.exit(subprocess.call(["dbus-run-session", "--", "xvfb-run", "-a", sys.executable,
                                  "-E", Path(__file__).resolve(), binary, *sys.argv[2:], "--worker"],
                                 env=env, cwd=home))

import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gio, GLib, Gtk

name = "org.freedesktop.Notifications"
path = "/org/freedesktop/Notifications"
xml = f"""<node><interface name="{name}">
<method name="GetServerInformation">
<arg direction="out" type="s"/><arg direction="out" type="s"/>
<arg direction="out" type="s"/><arg direction="out" type="s"/></method>
<method name="GetCapabilities"><arg direction="out" type="as"/></method>
<method name="Notify">
<arg type="s"/><arg type="u"/><arg type="s"/><arg type="s"/><arg type="s"/>
<arg type="as"/><arg type="a{{sv}}"/><arg type="i"/>
<arg direction="out" type="u"/></method>
</interface></node>"""
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
node = Gio.DBusNodeInfo.new_for_xml(xml)
calls = []


def method(connection, sender, object_path, interface, member, params, invocation):
    if member == "GetServerInformation":
        reply = GLib.Variant("(ssss)", ("fixture", "local", "1", "1.2"))
    elif member == "GetCapabilities":
        reply = GLib.Variant("(as)", (["body"],))
    else:
        calls.append(params.unpack())
        if len(calls) > 1:
            invocation.return_dbus_error(name + ".Rejected", "test failure")
            return
        reply = GLib.Variant("(u)", (1,))
    invocation.return_value(reply)


registration = bus.register_object(path, node.interfaces[0], method)
result = bus.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus",
                       "org.freedesktop.DBus", "RequestName", GLib.Variant("(su)", (name, 4)),
                       None, Gio.DBusCallFlags.NONE, 1000)
assert result.unpack() == (1,)
context = GLib.MainContext.default()


def until(condition):
    end = time.monotonic() + 3
    while not condition():
        assert time.monotonic() < end
        context.iteration(False)
        time.sleep(.002)


for status in (0, 1):
    p = subprocess.Popen([sys.argv[2], "-L", sys.argv[3], binary], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        until(lambda: p.poll() is not None)
        out, err = p.communicate()
        assert p.returncode == status and not out, (p.returncode, err)
        assert len(calls) == status + 1
        app, replace, icon, summary, body, actions, hints, expiry = calls[-1]
        assert (app, replace, icon, summary, body, actions) == (
            "Sample Notification", 0, "", "Sample Notification", "Just a test", [])
    finally:
        if p.poll() is None:
            p.kill()
        p.wait()
    if not status:
        window = Gtk.Window(title=summary)
        label = Gtk.Label(label=body)
        window.add(label)
        window.show_all()
        until(lambda: window.get_mapped() and label.get_mapped())
        assert label.get_text() == "Just a test"
        window.get_display().sync()
        subprocess.run(["xdotool", "search", "--onlyvisible", "--name", "^Sample Notification$"],
                       check=True, timeout=1, stdout=subprocess.DEVNULL)
        window.close()
        until(lambda: not window.get_mapped())
bus.unregister_object(registration)
print(binary, "private Notify payload, mapped fixture, close and rejection passed")

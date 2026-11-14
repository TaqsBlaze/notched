#!/usr/bin/python3
"""Run real notification/action checks on an isolated session bus and screen."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

import dbus
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

ROOT = Path(__file__).resolve().parents[1]

if "--private-session" not in sys.argv:
    raise SystemExit(subprocess.call(["dbus-run-session", "--", sys.executable, __file__, "--private-session"]))

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
actions = []
bus.add_signal_receiver(lambda notification_id, action: actions.append(str(action)),
                        signal_name="ActionInvoked", dbus_interface="org.freedesktop.Notifications")
with tempfile.TemporaryDirectory(prefix="notched-overlay-") as config:
    Path(config, "plasmanotifyrc").write_text(
        "[Applications][org.kde.notched.browser]\nShowPopups=false\nShowInHistory=false\n")
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software", XDG_CONFIG_HOME=config, QT_NO_XDG_DESKTOP_PORTAL="1", QT_QPA_PLATFORMTHEME="", GTK_USE_PORTAL="0")
    runner = subprocess.Popen(["/usr/lib/qt6/bin/qmltestrunner", "-input", str(ROOT / "tests/fixtures/notification_overlay.qml")], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    try:
        deadline = time.monotonic() + 6
        while not bus.name_has_owner("org.freedesktop.Notifications"):
            if runner.poll() is not None or time.monotonic() > deadline:
                output = runner.communicate(timeout=1)[0]
                raise RuntimeError("Notification test service did not start:\n" + output)
            time.sleep(.02)
        service = dbus.Interface(bus.get_object("org.freedesktop.Notifications", "/org/freedesktop/Notifications"),
                                 "org.freedesktop.Notifications")
        notification_ids = []
        for index in range(3):
            notification_ids.append(service.Notify("Notched test", dbus.UInt32(0), str(ROOT / "contents/icons/linkedin.svg"), "LinkedIn",
                           f"Isolated browser notification {index}", dbus.Array(["default", "Open source tab"], signature="s"),
                           dbus.Dictionary({"desktop-entry": "org.kde.notched.browser", "x-kde-origin-name": "linkedin.com"}, signature="sv"),
                           dbus.Int32(0)))
        service.Notify("Notched test", notification_ids[0], str(ROOT / "contents/icons/linkedin.svg"), "LinkedIn",
                       "Updated isolated notification", dbus.Array(["default", "Open source tab"], signature="s"),
                       dbus.Dictionary({"desktop-entry": "org.kde.notched.browser", "x-kde-origin-name": "linkedin.com"}, signature="sv"), dbus.Int32(0))
        context = GLib.MainContext.default()
        while runner.poll() is None and time.monotonic() < deadline + 5:
            while context.pending():
                context.iteration(False)
            time.sleep(.02)
        output = runner.communicate(timeout=1)[0]
        while context.pending():
            context.iteration(False)
        print(output)
        if runner.returncode or actions != ["default"]:
            raise RuntimeError(f"Overlay action check failed: return={runner.returncode}, actions={actions}")
    finally:
        if runner.poll() is None:
            runner.terminate()
            runner.communicate(timeout=3)

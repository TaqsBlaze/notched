#!/usr/bin/python3
"""Forward LinkedIn badge counts between Firefox and KDE desktop notifications."""
import json
import os
from pathlib import Path
import struct
import sys
import tempfile
import time
import uuid

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

MAX_FRAME = 65536


class Frames:
    """Decode native-messaging frames, including fragmented pipe reads."""
    def __init__(self):
        self.buffer = bytearray()

    def feed(self, data):
        self.buffer.extend(data)
        messages = []
        while len(self.buffer) >= 4:
            size = struct.unpack_from("=I", self.buffer)[0]
            if size > MAX_FRAME:
                raise ValueError("Native message is too large")
            if len(self.buffer) < size + 4:
                break
            messages.append(json.loads(self.buffer[4:size + 4]))
            del self.buffer[:size + 4]
        return messages


def write_message(message):
    data = json.dumps(message).encode("utf-8")
    sys.stdout.buffer.write(struct.pack("=I", len(data)) + data)
    sys.stdout.buffer.flush()


class WindowFocus(dbus.service.Object):
    """Keep KWin's asynchronous script alive until its completion callback."""
    def __init__(self, bus, browser_pid):
        super().__init__(bus, "/org/kde/notched/browser")
        self.bus = bus
        self.browser_pid = browser_pid
        self.pending = {}

    def restore(self, title):
        name = "notched-browser-focus-" + uuid.uuid4().hex
        code = f"""
const title = {json.dumps(title)};
try {{
    const candidates = workspace.windowList().filter(w =>
        Number(w.pid) === {int(self.browser_pid)} && String(w.resourceClass).includes("firefox") &&
        (w.caption === title || String(w.caption).startsWith(title + " — ")));
    if (candidates.length === 1) {{
        candidates[0].minimized = false;
        workspace.activeWindow = candidates[0];
    }}
}} finally {{
    callDBus({json.dumps(self.bus.get_unique_name())}, "/org/kde/notched/browser",
             "org.kde.notched.Browser", "FocusFinished", {json.dumps(name)});
}}
"""
        with tempfile.NamedTemporaryFile(mode="w", suffix=".js", prefix="notched-focus-", delete=False) as script:
            script.write(code)
            self.pending[name] = script.name
        try:
            script_id = int(self.bus.call_blocking("org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting",
                                                   "loadScript", "ss", (script.name, name)))
            if script_id < 0:
                self.cleanup(name)
                return
            self.bus.call_async("org.kde.KWin", f"/Scripting/Script{script_id}", "org.kde.kwin.Script",
                                "run", "", (), lambda: None, lambda error: self.cleanup(name))
            GLib.timeout_add_seconds(15, lambda: self.cleanup(name))
        except dbus.DBusException:
            self.cleanup(name)
            raise

    @dbus.service.method("org.kde.notched.Browser", in_signature="s", out_signature="")
    def FocusFinished(self, name):
        self.cleanup(str(name))

    def cleanup(self, name):
        path = self.pending.pop(name, None)
        if path:
            try:
                self.bus.call_async("org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting", "unloadScript", "s", (name,),
                                    lambda result: None, lambda error: None)
            except dbus.DBusException:
                pass
            Path(path).unlink(missing_ok=True)
        return False

    def close(self):
        for name in list(self.pending):
            self.cleanup(name)


class Bridge:
    """Keep notification IDs scoped to this browser connection and its tabs."""
    def __init__(self, notifications, send, icon, focus_window=None):
        self.notifications = notifications
        self.send = send
        self.icon = str(icon)
        self.tabs = {}
        self.pending_activation = {}
        self.focus_window = focus_window

    def handle(self, message):
        if not isinstance(message, dict):
            return
        if message.get("type") == "error":
            print("Notched browser: " + str(message.get("message", "Unknown error"))[:512], file=sys.stderr)
            return
        tab = message.get("tabId")
        if type(tab) is not int or tab < 0:
            return
        if message.get("type") == "focus":
            requested = self.pending_activation.pop(tab, None)
            title = message.get("title")
            if requested is not None and time.monotonic() - requested < 10 and isinstance(title, str) and 0 < len(title) <= 2048 and self.focus_window:
                self.focus_window(title)
            return
        if message.get("type") == "clear":
            self.clear(tab)
            return
        count = message.get("count")
        if message.get("type") != "badge" or type(count) is not int or not 0 <= count <= 9999:
            return
        if not count:
            self.clear(tab)
            return
        body = f"{count} unread notification{'s' if count != 1 else ''}. Click to open your LinkedIn tab."
        notification_id = self.notifications.Notify(
            "Notched Browser", dbus.UInt32(self.tabs.get(tab, 0)), self.icon,
            "LinkedIn", body, dbus.Array(["default", "Open LinkedIn tab"], signature="s"),
            dbus.Dictionary({"x-kde-origin-name": "linkedin.com", "desktop-entry": "org.kde.notched.browser"}, signature="sv"),
            dbus.Int32(0))
        self.tabs[tab] = int(notification_id)

    def clear(self, tab):
        notification_id = self.tabs.pop(tab, None)
        if notification_id is not None:
            try:
                self.notifications.CloseNotification(dbus.UInt32(notification_id))
            except dbus.DBusException:
                pass  # The server may already have expired this notification.

    def action(self, notification_id, action):
        if action != "default":
            return
        for tab, current in self.tabs.items():
            if current == int(notification_id):
                self.pending_activation = {tab: time.monotonic()}
                self.send({"type": "activate", "tabId": tab})
                break

    def closed(self, notification_id, reason):
        for tab, current in list(self.tabs.items()):
            if current == int(notification_id):
                del self.tabs[tab]


def main():
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    notifications = dbus.Interface(bus.get_object("org.freedesktop.Notifications", "/org/freedesktop/Notifications"),
                                   "org.freedesktop.Notifications")
    focus = WindowFocus(bus, os.getppid())
    bridge = Bridge(notifications, write_message, Path(__file__).with_name("linkedin.svg"), focus.restore)
    bus.add_signal_receiver(bridge.action, signal_name="ActionInvoked", dbus_interface="org.freedesktop.Notifications",
                            bus_name="org.freedesktop.Notifications", path="/org/freedesktop/Notifications")
    bus.add_signal_receiver(bridge.closed, signal_name="NotificationClosed", dbus_interface="org.freedesktop.Notifications",
                            bus_name="org.freedesktop.Notifications", path="/org/freedesktop/Notifications")
    loop = GLib.MainLoop()

    def server_restarted(name, old_owner, new_owner):
        if old_owner:
            # IDs belong to one server instance; never close or activate a
            # different app's notification after Plasma has restarted.
            bridge.tabs.clear()
            bridge.pending_activation.clear()
            loop.quit()

    bus.add_signal_receiver(server_restarted, signal_name="NameOwnerChanged", dbus_interface="org.freedesktop.DBus",
                            bus_name="org.freedesktop.DBus", path="/org/freedesktop/DBus",
                            arg0="org.freedesktop.Notifications")
    decoder = Frames()
    os.set_blocking(sys.stdin.fileno(), False)

    def read_input(fd, condition):
        try:
            data = os.read(fd, MAX_FRAME)
            if not data:
                loop.quit()
                return False
            for message in decoder.feed(data):
                bridge.handle(message)
        except (ValueError, TypeError, OSError, dbus.DBusException) as error:
            print(f"Notched browser bridge: {error}", file=sys.stderr)
            loop.quit()
            return False
        return True

    GLib.io_add_watch(sys.stdin.fileno(), GLib.IO_IN | GLib.IO_HUP | GLib.IO_ERR, read_input)
    write_message({"type": "ready"})
    try:
        loop.run()
    finally:
        for tab in list(bridge.tabs):
            bridge.clear(tab)
        focus.close()


if __name__ == "__main__":
    main()

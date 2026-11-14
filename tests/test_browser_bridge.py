import importlib.util
import json
from pathlib import Path
import struct
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("host", Path(__file__).parents[1] / "browser-extension/native/host.py")
host = importlib.util.module_from_spec(spec)
spec.loader.exec_module(host)


class Notifications:
    def __init__(self):
        self.calls = []
        self.closed = []

    def Notify(self, *args):
        self.calls.append(args)
        return args[1] or len(self.calls)

    def CloseNotification(self, notification_id):
        self.closed.append(notification_id)


class BrowserBridgeTests(unittest.TestCase):
    def setUp(self):
        self.notifications = Notifications()
        self.messages = []
        self.focused = []
        self.bridge = host.Bridge(self.notifications, self.messages.append, "/icons/linkedin.svg", self.focused.append)

    def test_replaces_badge_and_routes_action_to_exact_tab(self):
        self.bridge.handle({"type": "badge", "tabId": 42, "count": 3})
        self.bridge.handle({"type": "badge", "tabId": 42, "count": 4})
        self.assertEqual(self.notifications.calls[-1][1], 1)
        self.assertEqual(self.notifications.calls[-1][2], "/icons/linkedin.svg")
        self.assertEqual(self.notifications.calls[-1][6]["x-kde-origin-name"], "linkedin.com")
        self.bridge.action(1, "default")
        self.assertEqual(self.messages, [{"type": "activate", "tabId": 42}])
        self.bridge.action(999, "default")
        self.bridge.action(1, "other")
        self.assertEqual(len(self.messages), 1)

    def test_clear_read_badges_and_ignore_expired_notification_actions(self):
        self.bridge.handle({"type": "badge", "tabId": 7, "count": 1})
        self.bridge.closed(1, 1)
        self.bridge.action(1, "default")
        self.assertEqual(self.messages, [])
        self.bridge.handle({"type": "badge", "tabId": 7, "count": 2})
        self.bridge.handle({"type": "badge", "tabId": 7, "count": 0})
        self.assertEqual(self.notifications.closed, [2])
        self.assertEqual(self.bridge.tabs, {})

    def test_native_window_focus_requires_a_recent_notification_click(self):
        focus = {"type": "focus", "tabId": 42, "title": "Feed | LinkedIn"}
        self.bridge.handle(focus)
        self.assertEqual(self.focused, [])
        self.bridge.handle({"type": "badge", "tabId": 42, "count": 1})
        self.bridge.action(1, "default")
        self.bridge.closed(1, 3)
        self.bridge.handle(focus)
        self.assertEqual(self.focused, ["Feed | LinkedIn"])
        self.bridge.handle(focus)
        self.assertEqual(len(self.focused), 1)

    def test_kwin_script_uses_explicit_rpc_signature_and_lives_until_ack(self):
        class Bus:
            def __init__(self):
                self.calls = []
            def get_unique_name(self):
                return ":1.test"
            def call_blocking(self, service, path, interface, method, signature, args):
                self.calls.append((method, signature, args))
                return 7
            def call_async(self, service, path, interface, method, signature, args, reply, error):
                self.calls.append((method, signature, args))
        controller = host.WindowFocus.__new__(host.WindowFocus)
        controller.bus = Bus()
        controller.browser_pid = 123
        controller.pending = {}
        with patch.object(host.GLib, "timeout_add_seconds", return_value=1):
            controller.restore("Feed | LinkedIn")
        name, filename = next(iter(controller.pending.items()))
        self.assertTrue(Path(filename).exists())
        self.assertEqual(controller.bus.calls[0][0:2], ("loadScript", "ss"))
        self.assertEqual(controller.bus.calls[1][0:2], ("run", ""))
        controller.FocusFinished(name)
        self.assertFalse(Path(filename).exists())
        self.assertEqual(controller.pending, {})
        self.assertEqual(controller.bus.calls[-1][0:2], ("unloadScript", "s"))

    def test_invalid_frames_and_messages(self):
        for payload in [None, [], {"type": "badge", "tabId": True, "count": 5},
                        {"type": "badge", "tabId": 7, "count": -1},
                        {"type": "badge", "tabId": 7, "count": 10000},
                        {"type": "badge", "tabId": 7, "count": "3"}]:
            self.bridge.handle(payload)
        self.assertEqual(self.notifications.calls, [])
        with self.assertRaises(ValueError):
            host.Frames().feed(struct.pack("=I", host.MAX_FRAME + 1))

    def test_native_frames_can_arrive_fragmented_or_in_a_batch(self):
        def frame(message):
            data = json.dumps(message).encode()
            return struct.pack("=I", len(data)) + data
        first, second = {"type": "badge", "tabId": 1, "count": 2}, {"type": "clear", "tabId": 1}
        encoded = frame(first) + frame(second)
        decoder = host.Frames()
        self.assertEqual(decoder.feed(encoded[:6]), [])
        self.assertEqual(decoder.feed(encoded[6:]), [first, second])


if __name__ == "__main__":
    unittest.main()

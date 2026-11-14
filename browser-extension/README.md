# Notched Browser Bridge (Firefox)

Shows LinkedIn's unread notification and messaging counts in Notched, including
when Firefox is minimized. Clicking the notification activates the exact existing
LinkedIn tab and restores its browser window. It does not open a duplicate tab.

The extension watches LinkedIn's navigation badges and `(count)` tab title. It
sends a count and tab ID to a local native host. When clicked, it also passes
the tab title locally so KWin can restore the matching Firefox window on Wayland.
The host publishes a KDE notification with a LinkedIn icon and an Open action. No external server is used.
Auto-hidden popups remain in the notch’s unchecked history, including their Open
action while the source tab remains available.
The active LinkedIn tab is suppressed while its browser window is focused.
Repeated identical counts do not generate more notifications. Reading all items,
activating the tab, navigating away, or closing it clears its live notification.

## Install

Requires Firefox, Python 3, `python3-dbus`, `python3-gi`, and KDE Plasma 6.
From the repository root:

```sh
python3 browser-extension/install.py --notch-only
kpackagetool6 --type Plasma/Applet --upgrade .
```

The `--notch-only` option saves the existing KDE settings and disables separate
KDE popups and history entries for Firefox and this bridge. Notched still receives
the notifications. Other applications keep their existing notification behavior.
Reload the widget and Plasma after upgrading so the settings are applied. On a
systemd Plasma session:

```sh
systemctl --user restart plasma-plasmashell.service
```

In Firefox:

1. Open `about:debugging#/runtime/this-firefox`.
2. Click **Load Temporary Add-on**.
3. Select `browser-extension/manifest.json` from this repository.

This development install lasts until Firefox restarts. A permanent distribution
requires a Mozilla-signed add-on; no signature settings need to be disabled.
Existing LinkedIn tabs are attached automatically. New tabs attach on load.
If the native host was installed after loading the extension, it reconnects
within 30 seconds. A changed count then appears while the tab is in the background.

The native host is installed in `~/.local/share/notched/browser-bridge/`, with
its Firefox manifest at
`~/.mozilla/native-messaging-hosts/org.kde.notched.browser.json`.

To restore the saved KDE popup/history settings:

```sh
python3 browser-extension/install.py --restore-system-notifications
```

## Limits

This version detects LinkedIn counts, not individual message content. LinkedIn
may change its page markup, and detection may need updates. Other websites'
normal desktop notifications already appear in Notched; clicking works when the
browser supplies a default action. Exact tab selection for those notifications
is controlled by the website/browser. Other unread badge sites and Chromium
extensions are not included in this version. If multiple Firefox windows have
identical titles, the native focus fallback skips the ambiguous match.

## Tests

```sh
python3 tests/overlay-integration.py
node --test tests/browser-extension.test.cjs
python3 -m unittest discover -s tests -p 'test_*.py'
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
```

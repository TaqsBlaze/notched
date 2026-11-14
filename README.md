![alt notched](https://raw.githubusercontent.com/TaqsBlaze/notched/refs/heads/main/banner/notch.png)
# Notched

Notched is a KDE Plasma 6 plasmoid that turns the top-center area of the screen
into a floating, animated system hub inspired by the Dynamic Island concept.

It is designed to feel native to Plasma while remaining a standalone widget.

## Current features

- Floating pill shaped notch UI
- Centered top screen placement by default
- Hover expansion animation
- Drag to reposition
- Battery status integration
- Network status integration
- Live media player integration via MPRIS
- Scrollable notification list with a Clear all button
- Notification popups automatically hide after 10 seconds (paused while hovered)
- Unchecked notification history with per-item check and Clear all controls
- Notifications appear in a separate floating surface above application windows
- Clickable notifications that invoke the sender’s Open action
- Optional Firefox bridge for LinkedIn unread badges and exact-tab activation
- Basic configuration page for feature toggles and opacity

See [FEATURS.md](FEATURS.md) for the implementation checklist and other ideas discussed.

## Status

This project is under active development. The core widget shell and several live
data sources are already implemented, and the codebase is being extended toward
the full system hub

## Installation

First clone the project
```bash
git clone https://github.com/taqsblaze/notched
```

Navigate into the project directory
```bash
cd notched
```

Install or upgrade the plasmoid with:

```bash
kpackagetool6 --type Plasma/Applet --install .
```

If the widget is already installed and you want to refresh it from the source
tree, use:

```bash
kpackagetool6 --type Plasma/Applet --upgrade .
```

To remove it:

```bash
kpackagetool6 --type Plasma/Applet --remove org.kde.plasma.notched
```

## Project layout

- `metadata.json` — Plasma package metadata
- `contents/ui/main.qml` — applet entry point
- `contents/ui/Notch.qml` — notch shell, state machine, and layout
- `contents/ui/Battery.qml` — battery status view
- `contents/ui/Network.qml` — network status view
- `contents/ui/Media.qml` — live MPRIS media view
- `contents/ui/Notification.qml` — live notification view
- `contents/ui/ConfigGeneral.qml` — general settings page
- `contents/config/config.qml` — Plasma configuration model
- `contents/config/main.xml` — config storage schema
- `browser-extension/` — optional Firefox extension and local native host
- `tests/` — notification UI, history, overlay, and browser bridge checks

## Using notifications

Click the notch to cycle through its enabled views. The notification view shows
unchecked notification history, and the idle notch displays an unchecked count.

New notifications appear in a scrollable floating window above applications.
The popup hides after 10 seconds without new updates; hovering pauses that timer.
Auto-hide keeps unchecked entries and their available Open actions in history.
The history view stays open while you browse it.

- Click an actionable notification to open its source and mark it checked.
- Click **✓** to mark an entry checked without opening it.
- Click **Clear all** to clear unchecked notifications.
- Click **×** to leave history, or click the empty notification area to continue
  cycling through views.

History follows KDE’s read state and the notifications still retained by their
sending applications.

## Browser tab notifications

See [the Firefox bridge setup](browser-extension/README.md) to surface LinkedIn
unread badges even when the browser is minimized, with a LinkedIn icon and a
click action that restores the source tab. Its `--notch-only` setup option
disables duplicate KDE browser popups and history entries. Regular browser
desktop notifications use the browser’s own default action when clicked.

## Configuration

The current general settings page lets you toggle:

- Battery
- Media
- Network
- Notifications

It also exposes notch background opacity.

## Notes

- The widget uses QML and KDE Plasma modules, including Kirigami and KItemModels.
  The optional browser bridge also requires Python 3, D-Bus, and PyGObject.
- The notch is intentionally rendered without Plasma’s default gray applet
  background.
- Notification mode reacts to active notifications and automatically switches
  the notch into the notification state and restores the previous view when cleared.
- Auto-hide keeps unchecked notifications available in the notification view.
  New or updated notifications restart the 10-second popup timer.
- Opening a notification or marking it checked removes it from the unchecked list.
  Clear all empties that list. The history view stays open until you close it.
- A count on the idle notch indicates available unchecked notifications.
- Clicking the empty notification area continues cycling through views.

## Tests

Run the notification UI tests with Qt 6's `qmltestrunner` (including QtTest and the
KDE QML modules):

```bash
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
```

The browser bridge and floating notification surface also have isolated tests:

```bash
node --test tests/browser-extension.test.cjs
python3 -m unittest discover -s tests -p 'test_*.py'
python3 tests/overlay-integration.py
```

## License

[GPL-3+](LICENSE)


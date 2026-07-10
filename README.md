![alt notched](https://raw.githubusercontent.com/TaqsBlaze/notched/refs/heads/main/banner/notch.png)
# Notched

Notched is a KDE Plasma 6 plasmoid that turns the top-center area of the screen
into a floating, animated system hub inspired by the Dynamic Island concept.

It is designed to feel native to Plasma while remaining a standalone widget.

## Current features

- Floating pill-shaped notch UI
- Centered top-screen placement by default
- Hover expansion animation
- Drag to reposition
- Battery status integration
- Network status integration
- Live media player integration via MPRIS
- Live notification display via KDE’s notification framework
- Basic configuration page for feature toggles and opacity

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

## Configuration

The current general settings page lets you toggle:

- Battery
- Media
- Network
- Notifications

It also exposes notch background opacity.

## Notes

- The widget uses QML and KDE Plasma Frameworks only.
- The notch is intentionally rendered without Plasma’s default gray applet
  background.
- Notification mode reacts to active notifications and automatically switches
  the notch into the notification state.

## License

[GPL-3+](LICENSE)


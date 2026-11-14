# Feature checklist

Features and ideas discussed for Notched. ✅ means implemented; ☐ means not
implemented. Suggested ideas below are options for future work, not scheduled
commitments.

## Notification features

| Status | Feature | Current behavior |
| --- | --- | --- |
| ✅ | Scrollable notifications | Bounded list with a scrollbar and wrapped text. |
| ✅ | Clear button | Clear all removes unchecked notifications from the notch. |
| ✅ | Automatic popup clearing | Popups hide after 10 seconds without new updates; unchecked history is retained. |
| ✅ | Notification sound | Bundled chime plays for new and updated notifications; respects Do Not Disturb and a sound toggle, without replaying history. |
| ✅ | Pause while hovered | Hovering pauses the popup timer. |
| ✅ | Unchecked notification history | Switching to the notification view shows unchecked entries still retained by KDE and their sending applications. |
| ✅ | Mark individual notifications checked | The check button removes an entry from the unchecked list without opening it. |
| ✅ | Idle unchecked count | The idle notch indicates how many unchecked notifications are available. |
| ✅ | Keep history open while browsing | History stays open until closed or cycled away from an empty view. |
| ✅ | Empty-view cycling | Clicking the empty notification area continues cycling through enabled views. |
| ✅ | Notifications above application windows | A separate KWin critical-notification surface keeps alerts above applications without stealing keyboard focus. |
| ✅ | Open notifications when clicked | Invokes the sender’s default action when one is available and marks the entry checked. |
| ✅ | Return to the previous view | Auto-hiding or closing the notification panel restores the previous notch view. |

## System controls and icon design

| Status | Feature | Current behavior / scope |
| --- | --- | --- |
| ✅ | Brightness controls | Independent sliders for supported displays, synchronized with KDE brightness changes. |
| ✅ | Volume controls | Output volume from 0–100%, with a separate mute button. |
| ✅ | Microphone mute | Mute or unmute the preferred input independently from output audio. |
| ✅ | Audio output selection | Switch between available output devices. |
| ✅ | Battery status and settings | Percentage, charging state, time estimates, charge-limit information, and a shortcut to KDE energy settings. |
| ✅ | Power profiles | Select Save, Balanced, or Performance when supported; inhibited choices are disabled. |
| ✅ | Session power controls | Lock, confirmed Sleep, and KDE confirmation dialogs for Restart and Shut down. |
| ✅ | Custom interface icons | 38 authored SVG icons with consistent geometry across controls, battery, network, media, and notifications. |
| ✅ | Shared visual design | Graphite surfaces, restrained blue accents, keyboard focus states, and a panel that scrolls on shorter screens. |
| ✅ | Control header cycling | Clicking the control-centre title or next arrow continues through enabled views. |
| ✅ | Control visibility settings | Separate toggles for brightness, audio, power, battery, and network. |

Charging thresholds are edited in KDE’s native settings when supported by the
hardware. The notch does not offer an unsupported charging on/off switch.

## Browser integration

| Status | Feature | Current behavior / remaining work |
| --- | --- | --- |
| ✅ | Browser desktop notifications | Browser notifications delivered through KDE appear in the notch. |
| ✅ | Detect unread LinkedIn tab badges | The Firefox bridge watches LinkedIn navigation badges and unread counts in the tab title, including background or minimized tabs. |
| ✅ | LinkedIn social icon | LinkedIn alerts display a bundled LinkedIn icon. |
| ✅ | Open the exact LinkedIn tab | Selects the existing source tab and restores its Firefox window, with a KWin fallback for Wayland. |
| ✅ | Avoid foreground and repeated alerts | Suppresses alerts for the active LinkedIn tab while Firefox is focused and avoids repeating unchanged counts. |
| ✅ | Browser alerts only in the notch | The optional `--notch-only` installer setting suppresses separate KDE Firefox/bridge popups and history entries. Previous settings can be restored. |
| ☐ | Permanent Firefox add-on installation | Currently loaded as a temporary development add-on; permanent distribution requires signing. |
| ☐ | Chromium unread-badge bridge | The unread-badge extension currently supports Firefox. |
| ☐ | Unread badges from other social websites | LinkedIn is the supported site for tab-badge detection. Normal KDE desktop notifications from other sites already work. |

See [the browser bridge setup](browser-extension/README.md) for installation,
permissions, supported scope, and limitations.

## Other ideas discussed

| Status | Suggested feature | Intended behavior |
| --- | --- | --- |
| ☐ | Live activities | Display download, file transfer, and timer progress, potentially with a compact progress ring. |
| ☐ | Rich notification actions | Reply inline or open individual notification links. Default Open actions are already implemented. |
| ✅ | Audio controls | Volume, microphone mute, and output selection are implemented in the control centre. |
| ☐ | Clipboard history | Search and paste recently copied text from the notch. |
| ☐ | Focus / Pomodoro mode | Start a focus timer, silence notifications, and show a countdown. |
| ☐ | Upcoming calendar events | Surface the next meeting with a join button. |
| ☐ | Quick settings | Bluetooth, Do Not Disturb, and night light remain future work. Power profiles are implemented above. |
| ☐ | Media gestures | Scroll over the media view to adjust volume and middle-click to pause or resume playback. |

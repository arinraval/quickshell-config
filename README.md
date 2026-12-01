# Quickshell Config

A personal desktop shell for Hyprland, built with Quickshell and QML.
Designed around my own workflow, with an emphasis on simplicity,
modularity, customisation, and intuitive interactions.

The project draws inspiration from KDE Plasma, Caelestia,
macOS Spotlight, vertical tabs, and other interfaces.

![Desktop overview](screenshots/desktop.png)

## Features

### Desktop Interface

- Floating vertical taskbar with configurable appearance
- Unified pinned and running applications
- Application grouping and window count indicators
- Persistent application pinning
- Spotlight-style application launcher
- Custom application icon overrides
- Native Alt+Tab window switcher with MRU ordering
- Notification centre with integrated system tray
- Global keyboard shortcuts

### System Applets

- Wi-Fi and Ethernet management through `NetworkManager`
- Bluetooth device discovery, pairing, and connection management
- Volume controls through PipeWire
- Screen brightness controls
- Battery monitoring through UPower
- Digital clock and interactive calendar
- Current weather and five-day forecast through Open-Meteo
- Power menu with confirmation prompts

### Media Controls

- Native MPRIS integration
- Track information and album artwork
- Playback controls
- Seekable playback progress
- Shuffle and repeat controls
- Automatic media player detection

### Notifications

- Native desktop notification daemon
- Temporary notification popups
- Notification history and unread indicators
- Individual and bulk notification dismissal
- Do Not Disturb mode
- Application-provided notification actions

### On-Screen Displays (OSDs)

- Volume and mute status
- Screen brightness
- Microphone mute status
- Caps Lock status
- Animated appearance and automatic dismissal

### Appearance and Architecture

- Centralised theme configuration
- Modular and reusable QML components
- Coloured Lucide SVG icons
- Dynamic icons reflecting system states
- Animated hover effects
- Animated popup opening and dismissal
- Consistent Catppuccin-inspired colour palette

## Screenshots

### Application Launcher

<p align="center">
  <img src="screenshots/spotlight.png" width="55%">
</p>

### Window Switcher

<p align="center">
  <img src="screenshots/switcher.png" width="90%">
</p>

### Audio and Notifications

<p align="center">
  <img src="screenshots/media.png" width="45%">
  <img src="screenshots/notifications.png" width="45%">
</p>

### Calendar and Weather

<p align="center">
  <img src="screenshots/calendar.png" width="45%">
  <img src="screenshots/weather.png" width="45%">
</p>

## Dependencies

- Hyprland
- Quickshell
- Papirus icon theme
- PipeWire
- WirePlumber
- NetworkManager
- UPower
- BlueZ
- brightnessctl
- hyprshutdown
- curl

On Arch Linux:

```bash
sudo pacman -S --needed quickshell papirus-icon-theme \
    pipewire wireplumber networkmanager upower \
    bluez bluez-utils brightnessctl hyprshutdown curl git
```

Ensure `NetworkManager` and Bluetooth services are running
if their respective applets are required.

### Optional Dependencies

- `playerctl` — multimedia keyboard shortcuts
- `soloist-mpris` — MPRIS integration for Spotify Soloist

Spotify-specific software is **not** required for media controls.
Any compatible MPRIS media player can be used.

## Installation

Back up any existing Quickshell configuration before proceeding.

```bash
git clone https://github.com/arinraval/quickshell-config.git \
    ~/.config/quickshell
```

Launch Quickshell:

```bash
qs
```

Alternatively, run it as a detached process:

```bash
qs -d
```

To launch Quickshell automatically, add it to your Hyprland
autostart configuration.

## Taskbar Controls

| Input                          | Action                      |
| ------------------------------ | --------------------------- |
| Click Arch logo                | Toggle application launcher |
| Left-click                     | Launch or focus application |
| Left-click focused application | Cycle between windows       |
| Middle-click                   | Launch another instance     |
| Right-click                    | Open pin/unpin menu         |

## Keyboard Shortcuts

The following shortcuts are used in my Hyprland configuration.

| Shortcut            | Action                              |
| ------------------- | ----------------------------------- |
| Super + Space       | Toggle application launcher         |
| Super + Escape      | Toggle power menu                   |
| Escape              | Dismiss popup                       |
| Up / Down           | Navigate application results        |
| Enter               | Launch selected application         |
| Volume keys         | Adjust volume and show OSD          |
| Brightness keys     | Adjust brightness and show OSD      |
| Microphone mute key | Toggle microphone mute and show OSD |
| Caps Lock           | Toggle Caps Lock and show OSD       |
| Alt + Tab           | Cycle through windows               |
| Alt + Shift + Tab   | Cycle backwards                     |
| Release Alt         | Activate selected window            |
| Alt + Escape        | Cancel window switching             |

Global shortcuts and OSD triggers require corresponding
bindings in the Hyprland configuration.

## Customisation

Most appearance-related properties are centralised in
`src/Theme.qml`, including:

- Colours
- Typography
- Icon sizes
- Applet and popup dimensions
- Spacing and padding
- Border radii
- Animation durations

Individual applets can be modified in `src/applets/`,
while reusable interface components are located in
`src/components/`.

The desktop layout is defined in `shell.qml`.

Custom SVG icons are stored in `icons/`, grouped by purpose.

## Credits

- [Quickshell](https://quickshell.org/)
- [Hyprland](https://hypr.land/)
- [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
- [Lucide](https://lucide.dev/)
- [Catppuccin](https://catppuccin.com/)
- [Open-Meteo](https://open-meteo.com/)

## License

This project is licensed under the MIT License.
See [LICENSE](LICENSE) for details.

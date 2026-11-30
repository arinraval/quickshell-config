# Quickshell Config

A personal desktop shell for Hyprland, built with Quickshell and QML.
Designed around my own workflow, with an emphasis on simplicity,
modularity, customisation, and intuitive interactions.

The project draws inspiration from KDE Plasma, Caelestia,
macOS Spotlight, vertical tabs, and other interfaces.

> **Note:** This configuration is currently under active development.
> Features, appearance, functionality, and configuration structure
> may change. Bugs and incomplete implementations are to be expected.

## Features

### Desktop Interface
- Floating vertical taskbar with configurable appearance
- Unified pinned and running applications
- Application grouping and window count indicators
- Persistent application pinning
- Spotlight-style application launcher
- Custom application icon overrides
- Dynamic system tray
- Global keyboard shortcuts

### System Applets
- Wi-Fi and Ethernet management through NetworkManager
- Bluetooth device discovery, pairing, and connection management
- Volume controls through PipeWire
- Screen brightness controls
- Battery monitoring through UPower
- Digital clock and date display
- Current weather information through Open-Meteo
- Power menu with confirmation prompts

### Media Controls
- Native MPRIS integration
- Track information and album artwork
- Playback controls
- Seekable playback progress
- Shuffle and repeat controls
- Automatic media player detection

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

Ensure NetworkManager and Bluetooth services are running
if their respective applets are required.

### Optional Dependencies

- `playerctl` — multimedia keyboard shortcuts
- `soloist-mpris` — MPRIS integration for Spotify Soloist

Spotify-specific software is not required for media controls.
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
| Right-click                    | Open pin/unpin menu          |

## Keyboard Shortcuts

The following shortcuts are used in my Hyprland configuration.

| Shortcut             | Action                       |
| -------------------- | ---------------------------- |
| Super + Space        | Toggle application launcher  |
| Super + Escape       | Toggle power menu            |
| Escape               | Dismiss popup                |
| Up / Down            | Navigate application results |
| Enter                | Launch selected application  |
| Volume keys          | Adjust volume and show OSD   |
| Brightness keys      | Adjust brightness and show OSD |
| Microphone mute key  | Toggle microphone mute and show OSD |
| Caps Lock            | Toggle Caps Lock and show OSD |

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

## Roadmap

- [x] Application launcher
- [x] Unified taskbar
- [x] Application grouping
- [x] Persistent application pinning
- [x] Clock and date
- [x] Weather indicator
- [x] Audio controls
- [x] Brightness controls
- [x] Network controls
- [x] Bluetooth controls
- [x] Battery indicator
- [x] MPRIS media controls
- [x] System tray
- [x] Power menu
- [x] On-screen displays
- [x] Custom Lucide icons
- [x] Centralised theme configuration
- [ ] Notification daemon and notification centre
- [ ] Alt+Tab window switcher
- [ ] Calendar popup
- [ ] Weather forecast popup

## Project Philosophy

This project is primarily intended for my personal desktop
setup rather than as a general-purpose desktop shell.

The goal is to build an interface around my own workflow
and preferences, combining the flexibility of Hyprland
with the convenience of traditional desktop environments.

Features are implemented according to their practical
usefulness in my workflow, rather than for the sake of
feature completeness.

The configuration is publicly available for anyone who
wishes to use, modify, or take inspiration from it.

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

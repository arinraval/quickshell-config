# Quickshell Config

A personal desktop shell for Hyprland, built with Quickshell and QML.
Designed around my own workflow, with an emphasis on simplicity, modularity, customisation, and interactions.

The project draws inspiration from KDE plasma, Caelestia, macOS Spotlight, vertical tabs, and other interfaces.

*__Note__: This config is currently under active development. 
Features, appearance, functionality, and configuration structure may change frequently.
Bugs and incomplete implementatations are to be expected.*
## Features
- Vertical taskbar with configurable appearance
- Unified pinned and running applications
- Application grouping and window count indicators
- Persistent application pinning
- Spotlight-style application launcher
- Custom application icon overrides
- Animated hover effects and popups
- Digital clock and date display
- Weather indicator
- Modular QML components

## Dependencies
- Hyprland
- Quickshell
- Papirus icon theme
- curl
  
On Arch Linux (and other Arch-based distros):
```bash
sudo pacman -S --needed quickshell papirus-icon-theme curl git
```
## Installation
Back up any existing Quickshell configuration before proceeding
```bash
git clone https://github.com/arinraval/quickshell-config.git ~/.config/quickshell
```
Launch Quickshell:
```bash
qs
```
Run it as a detached process
```bash
qs -d
```
## Taskbar controls
| Input                          | Action                      |
| ------------------------------ | --------------------------- |
| Click Arch logo                | Toggle application launcher |
| Left-click                     | Launch or focus application |
| Left-click focused application | Cycle between windows       |
| Middle-click                   | Launch another instance     |
| Right-click                    | Open pin/unpin menu         |

## Roadmap
- [X] Application launcher
- [X] Unified taskbar
- [X] Application grouping
- [X] Persistent application pinning
- [X] Clock and date
- [X] Weather indicator
- [ ] Workspace indicators
- [ ] Calendar popup
- [ ] Weather forecast popup
- [ ] Audio controls
- [ ] Network controls
- [ ] Bluetooth controls
- [ ] Battery indicator
- [ ] Media controls
- [ ] System tray
- [ ] Notification centre
- [ ] Window switcher
- [ ] Central theme configuration
      
_This roadmap is subject to change_

## Project Philosophy
This project is primarily intended for my personal desktop setup rather than adopting an existing desktop shell.
The goal is to build an interface around my workflow and preferences.

## Credits
- Quickshell
- Papirus
- Lucide
- Open-Meteo

## License
This project is licensed under the MIT license (see `LICENSE`).

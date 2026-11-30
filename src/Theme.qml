pragma Singleton

import Quickshell
import QtQuick

Singleton {
    // Colours
    property color background: "#18181b"
    property color surface: "#27272a"
    property color hover: "#3f3f46"
    property color foreground: "#f4f4f5"
    property color muted: "#a1a1aa"
    property color accent: "#89b4fa"

    // Status colours
    property color success: "#a6e3a1"
    property color warning: "#f9e2af"
    property color error: "#f38ba8"

    // Typography
    property string fontFamily: "Inter"
    property int fontSize: 13
    property int fontSizeSmall: 11
    property int fontSizeLarge: 16
    property int fontSizeTiny: 10

    // Geometry
    property int barWidth: 48
    property int iconSize: 24
    property int radius: 8
    property int padding: 8
    property int spacing: 6
    property int margin: 4

    property int radiusSmall: 6
    property int radiusLarge: 10

    // Borders
    property color borderColor: "#45454d"
    property int borderWidth: 1

    // Animations
    property int animationFast: 100
    property int animationNormal: 200
    property int animationSlow: 300

    // Taskbar
    property int taskbarIconSize: 28
    property int taskbarButtonMargin: 8
    property int taskbarSpacing: 4
    property int taskbarIndicatorWidth: 3
    property int taskbarIndicatorHeight: 14
    property int taskbarIndicatorFocusedHeight: 22

    // Colours
    property color running: "#9399b2"
    property color highlight: "#26ffffff"

    // System tray
    property int trayIconSize: 20
    property int trayItemSize: 32
    property int traySpacing: 4
    property int trayRadius: 6
    property color trayHoverColor: hover

    // Audio
    property int audioIconSize: 24
    property int audioItemSize: 40
    property int audioPopupWidth: 280
    property int audioPopupHeight: 125
    property real audioVolumeStep: 0.05

    // Battery
    property int batteryIconSize: 24
    property int batteryItemSize: 40
    property int batteryPopupWidth: 280

    property real batteryLowThreshold: 0.20
    property real batteryCriticalThreshold: 0.10

    property color batteryFullColor: success
    property color batteryChargingColor: accent
    property color batteryLowColor: warning
    property color batteryCriticalColor: error

    // Separators
    property int separatorWidth: 28
    property int separatorHeight: 1
    property int separatorSpacing: 8
    property color separatorColor: "#40ffffff"

    // Shared applet styling
    property int appletSize: 40
    property int appletIconSize: 24
    property int appletPadding: 4
    property color appletHoverColor: highlight

    // Shared popup styling
    property int popupWidth: 280
    property int popupPadding: 16
    property int popupSpacing: 8
    property int popupOffset: 8
    property int popupAnimationDuration: 260
    property int popupFadeDuration: 180
    property real popupInitialScale: 0.08
    property color popupBackground: background
    property int popupRadius: radiusLarge

    // Network
    property int networkIconSize: appletIconSize
    property int networkItemSize: appletSize
    property int networkPopupWidth: 320
    property int networkListHeight: 240
    property int networkRowHeight: 40

    // Power menu
    property int powerIconSize: appletIconSize
    property int powerItemSize: appletSize
    property int powerPopupWidth: 220
    property int powerRowHeight: 36

    // Bluetooth
    property int bluetoothIconSize: appletIconSize
    property int bluetoothItemSize: appletSize
    property int bluetoothPopupWidth: 320
    property int bluetoothListHeight: 160
    property int bluetoothRowHeight: 40

    // Media player
    property int mediaArtworkSize: 64
    property int mediaIconSize: 20
    property int mediaButtonSize: 34
    property int mediaPlayButtonSize: 42
    property int mediaProgressHeight: 5

    property color mediaAccent: "#cba6f7"
    property color mediaButtonColor: surface
    property color mediaProgressBackground: surface

    // On-screen display
    property int osdWidth: 320
    property int osdHeight: 60
    property int osdIconSize: 26
    property int osdPadding: 18
    property int osdBottomMargin: 70
    property int osdDuration: 1500
    property int osdAnimationDuration: 150
    property int osdBarHeight: 8

    property color osdBackground: "#E6313244"
    property color osdTrackColor: "#45475a"
    property color osdVolumeColor: "#89b4fa"
    property color osdBrightnessColor: "#f9e2af"

    // Notifications
    property int notificationIconSize: appletIconSize
    property int notificationItemSize: appletSize
    property int notificationPopupWidth: 340
    property int notificationListHeight: 420

    property int notificationCardPadding: 12
    property int notificationAppIconSize: 20

    property int notificationToastWidth: 340
    property int notificationToastMargin: 16
    property int notificationToastDuration: 5000

    property color notificationUnreadColor: accent
    property color notificationDndColor: error
    property color notificationCardColor: surface

    // Window switcher
    property int switcherMaxWidth: 800
    property int switcherTileWidth: 120
    property int switcherTileHeight: 116
    property int switcherIconSize: 48
    property int switcherPadding: 16
    property int switcherSpacing: 8

    property color switcherBackground: popupBackground
    property color switcherSelectedColor: surface
    property color switcherSelectedBorder: accent
}
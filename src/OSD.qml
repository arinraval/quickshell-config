import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

import qs.src

PanelWindow {
    id: root

    // OSD state
    property url iconSource: ""
    property real level: 0
    property color accentColor: Theme.accent
    property string label: ""
    property bool showBar: true

    // Window configuration
    anchors.bottom: true

    margins.bottom: Theme.osdBottomMargin

    implicitWidth: Theme.osdWidth
    implicitHeight: Theme.osdHeight

    color: "transparent"
    visible: false
    focusable: false

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"

    // Allow clicks to pass through
    mask: Region {}

    // Display the OSD
    function display(icon, value, accent, text, bar) {
        iconSource = icon
        level = Math.max(0, Math.min(1, value))
        accentColor = accent
        label = text
        showBar = bar

        fadeOut.stop()

        if (!visible) {
            background.opacity = 0
            visible = true
        }

        fadeIn.restart()
        dismissTimer.restart()
    }

    // Volume
    function showVolume(data) {
        const match = data.match(/Volume:\s*([\d.]+)/)

        if (!match)
            return

        const volume = Number(match[1])
        const muted = data.includes("[MUTED]")
        const path = "../icons/volume/"

        let icon

        if (muted)
            icon = "muted.svg"
        else if (volume === 0)
            icon = "zero-volume.svg"
        else if (volume < 0.66)
            icon = "medium-volume.svg"
        else
            icon = "high-volume.svg"

        display(
            Qt.resolvedUrl(path + icon),
            muted ? 0 : volume,
            muted ? Theme.error : Theme.osdVolumeColor,
            muted ? "Muted" : Math.round(volume * 100) + "%",
            true
        )
    }

    // Brightness
    function showBrightness(data) {
        const fields = data.trim().split(",")
        const percentage = parseFloat(fields[3])

        if (!Number.isFinite(percentage))
            return

        const brightness = percentage / 100
        const path = "../icons/brightness/"

        let icon

        if (brightness <= 0.3)
            icon = "sun-dim.svg"
        else if (brightness <= 0.7)
            icon = "sun-medium.svg"
        else
            icon = "sun.svg"

        display(
            Qt.resolvedUrl(path + icon),
            brightness,
            Theme.osdBrightnessColor,
            Math.round(percentage) + "%",
            true
        )
    }

    // Microphone mute
    function showMicrophone(data) {
        if (!data.includes("Volume:"))
            return

        const muted = data.includes("[MUTED]")

        display(
            Qt.resolvedUrl(
                "../icons/osd/"
                + (muted ? "mic-off.svg" : "mic.svg")
            ),
            0,
            muted ? Theme.error : Theme.success,
            muted ? "Microphone muted" : "Microphone unmuted",
            false
        )
    }

    // Caps Lock
    function showCapsLock(data) {
        try {
            const devices = JSON.parse(data)
            const keyboards = devices.keyboards ?? []

            const keyboard = keyboards.find(k => k.main)
                ?? keyboards[0]

            if (!keyboard || typeof keyboard.capsLock !== "boolean")
                return

            const enabled = keyboard.capsLock

            display(
                Qt.resolvedUrl(
                    "../icons/osd/"
                    + (enabled ? "case-upper.svg" : "case-lower.svg")
                ),
                0,
                enabled ? "#cba6f7" : Theme.muted,
                enabled ? "Caps Lock On" : "Caps Lock Off",
                false
            )
        } catch (error) {
            console.warn("OSD: Failed to read Caps Lock:", error)
        }
    }

    // IPC interface
    IpcHandler {
        target: "osd"

        function trigger(kind: string, data: string): void {
            switch (kind) {
            case "volume":
                root.showVolume(data)
                break
            case "brightness":
                root.showBrightness(data)
                break
            case "microphone":
                root.showMicrophone(data)
                break
            case "capslock":
                root.showCapsLock(data)
                break
            }
        }
    }

    // Automatic dismissal
    Timer {
        id: dismissTimer

        interval: Theme.osdDuration
        repeat: false

        onTriggered: fadeOut.restart()
    }

    NumberAnimation {
        id: fadeIn

        target: background
        property: "opacity"

        to: 1
        duration: Theme.osdAnimationDuration
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeOut

        target: background
        property: "opacity"

        to: 0
        duration: Theme.osdAnimationDuration
        easing.type: Easing.InCubic

        onFinished: root.visible = false
    }

    // OSD appearance
    Rectangle {
        id: background

        anchors.fill: parent

        radius: height / 2
        color: Theme.osdBackground

        border.color: Theme.borderColor
        border.width: Theme.borderWidth

        opacity: 0
        antialiasing: true

        // Volume and brightness layout
        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.osdPadding
            anchors.rightMargin: Theme.osdPadding

            spacing: 12
            visible: root.showBar

            IconImage {
                id: levelIcon

                anchors.verticalCenter: parent.verticalCenter

                width: Theme.osdIconSize
                height: width

                source: root.iconSource
                mipmap: true
            }

            // Progress bar
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter

                width: parent.width
                    - levelIcon.width
                    - percentageText.width
                    - parent.spacing * 2

                height: Theme.osdBarHeight
                radius: height / 2
                color: Theme.osdTrackColor

                clip: true

                Rectangle {
                    width: parent.width * root.level
                    height: parent.height

                    radius: parent.radius
                    color: root.accentColor

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.animationFast
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animationFast
                        }
                    }
                }
            }

            Text {
                id: percentageText

                anchors.verticalCenter: parent.verticalCenter

                width: 48
                horizontalAlignment: Text.AlignRight

                text: root.label
                color: Theme.foreground

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }

        // Microphone and Caps Lock layout
        Row {
            anchors.centerIn: parent

            spacing: 12
            visible: !root.showBar

            IconImage {
                anchors.verticalCenter: parent.verticalCenter

                width: Theme.osdIconSize
                height: width

                source: root.iconSource
                mipmap: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: root.label
                color: Theme.foreground

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
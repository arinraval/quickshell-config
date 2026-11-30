import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire

import qs.src
import qs.src.components

import Quickshell.Io

AppletButton {
    id: root

    // PipeWire
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: sink?.audio != null
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    // Volume control
    function setVolume(value) {
        if (available)
            sink.audio.volume = Math.max(0, Math.min(1, value))
    }

    function toggleMute() {
        if (available)
            sink.audio.muted = !sink.audio.muted
    }

    // Brightness control
    property real brightness: 0
    property bool brightnessAvailable: false
    property int pendingBrightness: -1

    function setBrightness(value) {
        const percentage = Math.max(
            1, Math.min(100, Math.round(value * 100))
        )

        brightness = percentage / 100
        pendingBrightness = percentage

        applyBrightness()
    }

    function applyBrightness() {
        if (brightnessWrite.running || pendingBrightness < 0)
            return

        const percentage = pendingBrightness
        pendingBrightness = -1

        brightnessWrite.command = [
            "brightnessctl", "-c", "backlight",
            "set", percentage + "%"
        ]

        brightnessWrite.running = true
    }

    // Read current brightness
    Process {
        id: brightnessRead

        command: [
            "brightnessctl", "-c", "backlight", "-m", "info"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(",")
                const percentage = parseFloat(fields[3])

                if (Number.isFinite(percentage)) {
                    root.brightnessAvailable = true

                    if (!brightnessSlider.pressed
                        && !brightnessWrite.running
                        && root.pendingBrightness < 0) {
                        root.brightness = percentage / 100
                    }
                }
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.brightnessAvailable = false
        }
    }

    // Apply brightness changes
    Process {
        id: brightnessWrite

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Failed to change brightness")

            Qt.callLater(() => root.applyBrightness())
        }
    }

    // Synchronise brightness while popup is open
    Timer {
        interval: 1000
        repeat: true
        running: audioPopup.visible
        triggeredOnStart: true

        onTriggered: {
            if (!brightnessRead.running
                && !brightnessWrite.running
                && root.pendingBrightness < 0
                && !brightnessSlider.pressed) {
                brightnessRead.running = true
            }
        }
    }

    // Dynamic icon
    readonly property url volumeIcon: {
        const path = "../../icons/volume/"

        if (muted)
            return Qt.resolvedUrl(path + "muted.svg")

        if (volume === 0)
            return Qt.resolvedUrl(path + "zero-volume.svg")

        if (volume < 0.66)
            return Qt.resolvedUrl(path + "medium-volume.svg")

        return Qt.resolvedUrl(path + "high-volume.svg")
    }

    // Applet configuration
    iconSource: root.volumeIcon

    iconSize: Theme.audioIconSize
    itemSize: Theme.audioItemSize

    active: audioPopup.visible
    scrollEnabled: true

    onClicked: audioPopup.toggle()
    onMiddleClicked: root.toggleMute()

    onScrolled: delta => {
        if (delta !== 0) {
            root.setVolume(
                root.volume
                + Math.sign(delta) * Theme.audioVolumeStep
            )
        }
    }

    // Volume popup
    AppletPopup {
        id: audioPopup

        anchorItem: root
        popupWidth: Theme.audioPopupWidth

        body: [
            Text {
                text: "Audio"

                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeLarge
                font.bold: true
            },

            Text {
                width: parent.width

                text: root.sink?.description
                    || "No output device"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall

                elide: Text.ElideRight
            },

            Row {
                width: parent.width
                spacing: Theme.spacing

                IconImage {
                    id: muteIcon

                    anchors.verticalCenter: parent.verticalCenter

                    width: Theme.audioIconSize
                    height: width

                    source: root.volumeIcon

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.toggleMute()
                    }
                }

                Controls.Slider {
                    id: volumeSlider

                    width: parent.width
                        - muteIcon.width
                        - volumeText.width
                        - parent.spacing * 2

                    height: 32

                    from: 0
                    to: 1

                    enabled: root.available
                    value: root.volume

                    onMoved: root.setVolume(value)

                    background: Rectangle {
                        x: volumeSlider.leftPadding
                        y: volumeSlider.topPadding
                            + (volumeSlider.availableHeight - height) / 2

                        width: volumeSlider.availableWidth
                        height: 6
                        radius: height / 2

                        color: Theme.surface

                        Rectangle {
                            width: parent.width
                                * volumeSlider.visualPosition

                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }

                   handle: Rectangle {
                        x: volumeSlider.leftPadding
                            + volumeSlider.visualPosition
                            * (volumeSlider.availableWidth - width)

                        y: volumeSlider.topPadding
                            + (volumeSlider.availableHeight - height) / 2

                        implicitWidth: 14
                        implicitHeight: 14
                        radius: width / 2
                        color: Theme.foreground

                        HoverHandler {
                            cursorShape: volumeSlider.pressed
                                ? Qt.ClosedHandCursor
                                : Qt.OpenHandCursor
                        }
                    }
                }

                Text {
                    id: volumeText

                    anchors.verticalCenter: parent.verticalCenter

                    text: Math.round(root.volume * 100) + "%"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            },

            // Brightness slider
            Row {
                width: parent.width
                spacing: Theme.spacing

                IconImage {
                    id: brightnessIcon

                    anchors.verticalCenter: parent.verticalCenter

                    width: Theme.audioIconSize
                    height: width

                    source: {
                        const path = "../../icons/brightness/"

                        if (root.brightness <= 0.3)
                            return Qt.resolvedUrl(path + "sun-dim.svg")

                        if (root.brightness <= 0.7)
                            return Qt.resolvedUrl(path + "sun-medium.svg")

                        return Qt.resolvedUrl(path + "sun.svg")
                    }
                }

                Controls.Slider {
                    id: brightnessSlider

                    width: parent.width
                        - brightnessIcon.width
                        - brightnessText.width
                        - parent.spacing * 2

                    height: 32

                    from: 0.01
                    to: 1

                    enabled: root.brightnessAvailable
                    value: root.brightness

                    onMoved: root.setBrightness(value)

                    background: Rectangle {
                        x: brightnessSlider.leftPadding

                        y: brightnessSlider.topPadding
                            + (brightnessSlider.availableHeight - height) / 2

                        width: brightnessSlider.availableWidth
                        height: 6

                        radius: height / 2
                        color: Theme.surface

                        Rectangle {
                            width: parent.width
                                * brightnessSlider.visualPosition

                            height: parent.height
                            radius: parent.radius

                            color: Theme.brightnessColor
                        }
                    }

                    handle: Rectangle {
                        x: brightnessSlider.leftPadding
                            + brightnessSlider.visualPosition
                            * (brightnessSlider.availableWidth - width)

                        y: brightnessSlider.topPadding
                            + (brightnessSlider.availableHeight - height) / 2

                        implicitWidth: 14
                        implicitHeight: 14

                        radius: width / 2
                        color: Theme.foreground

                        HoverHandler {
                            cursorShape: brightnessSlider.pressed
                                ? Qt.ClosedHandCursor
                                : Qt.OpenHandCursor
                        }
                    }
                }

                Text {
                    id: brightnessText

                    anchors.verticalCenter: parent.verticalCenter

                    text: root.brightnessAvailable
                        ? Math.round(root.brightness * 100) + "%"
                        : "N/A"

                    color: Theme.foreground

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            },

            // Media playback controls
            MediaPlayer {
                popupOpen: audioPopup.visible
            }
        ]
    }
} //
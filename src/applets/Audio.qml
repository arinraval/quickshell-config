import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire

import qs.src
import qs.src.components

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
            }
        ]
    }
}
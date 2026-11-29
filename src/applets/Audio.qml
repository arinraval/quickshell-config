import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire

import qs.src

Rectangle {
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
    readonly property string volumeIcon: {
        if (muted || volume === 0)
            return "audio-volume-muted"
        if (volume < 0.33)
            return "audio-volume-low"
        if (volume < 0.66)
            return "audio-volume-medium"

        return "audio-volume-high"
    }

    // Applet appearance
    implicitWidth: Theme.audioItemSize
    implicitHeight: Theme.audioItemSize

    radius: width / 2

    color: mouse.containsMouse || audioPopup.visible
        ? Theme.highlight
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationFast
        }
    }

    IconImage {
        anchors.centerIn: parent

        width: Theme.audioIconSize
        height: width

        source: Quickshell.iconPath(root.volumeIcon)
        mipmap: true
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true

        cursorShape: Qt.PointingHandCursor

        acceptedButtons: Qt.LeftButton | Qt.MiddleButton

        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                root.toggleMute()
            else
                audioPopup.visible = !audioPopup.visible
        }

        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0) {
                root.setVolume(
                    root.volume
                    + Math.sign(wheel.angleDelta.y)
                    * Theme.audioVolumeStep
                )
            }
        }
    }

    // Volume popup
    PopupWindow {
        id: audioPopup

        anchor.item: root
        anchor.edges: Edges.Right
        anchor.gravity: Edges.Right
        anchor.margins.right: Theme.padding

        implicitWidth: Theme.audioPopupWidth
        implicitHeight: Theme.audioPopupHeight

        visible: false
        grabFocus: true
        color: "transparent"

        Rectangle {
            anchors.fill: parent

            color: Theme.background
            radius: Theme.radiusLarge

            border.color: Theme.borderColor
            border.width: Theme.borderWidth

            Column {
                anchors.fill: parent
                anchors.margins: Theme.padding * 2

                spacing: Theme.spacing

                Text {
                    text: "Audio"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                }

                Text {
                    width: parent.width

                    text: root.sink?.description
                        || "No output device"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall

                    elide: Text.ElideRight
                }

                Row {
                    width: parent.width
                    spacing: Theme.spacing

                    IconImage {
                        id: muteIcon

                        anchors.verticalCenter: parent.verticalCenter

                        width: Theme.audioIconSize
                        height: width

                        source: Quickshell.iconPath(root.volumeIcon)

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
            }
        }
    }
}
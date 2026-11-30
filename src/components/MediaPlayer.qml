import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris

import qs.src

Column {
    id: root

    width: parent.width
    spacing: Theme.popupSpacing

    property bool popupOpen: false

    // Media player selection
    readonly property var players: Mpris.players.values

    readonly property var player:
        players.find(p => p.isPlaying)
        ?? players.find(p => p.trackTitle !== "")
        ?? players[0]
        ?? null

    readonly property bool playing:
        player?.isPlaying ?? false

    readonly property bool hasProgress:
        player !== null
        && player.positionSupported
        && player.lengthSupported
        && player.length > 0

    readonly property bool canSeek:
        hasProgress && player.canSeek

    visible: player !== null

    // Resolve media icons
    function mediaIcon(name) {
        return Qt.resolvedUrl(
            "../../icons/media/" + name + ".svg"
        )
    }

    // Format playback time
    function formatTime(seconds) {
        if (!Number.isFinite(seconds) || seconds < 0)
            return "0:00"

        const minutes = Math.floor(seconds / 60)
        const remaining = Math.floor(seconds % 60)

        return minutes + ":"
            + String(remaining).padStart(2, "0")
    }

    // Cycle repeat modes
    function toggleRepeat() {
        if (!player?.canControl || !player.loopSupported)
            return

        switch (player.loopState) {
        case MprisLoopState.None:
            player.loopState = MprisLoopState.Playlist
            break

        case MprisLoopState.Playlist:
            player.loopState = MprisLoopState.Track
            break

        default:
            player.loopState = MprisLoopState.None
            break
        }
    }

    // Update playback position while popup is open
    Timer {
        interval: 500
        repeat: true
        triggeredOnStart: true

        running: root.popupOpen
            && root.visible
            && root.playing
            && root.hasProgress
            && !seekSlider.pressed

        onTriggered: root.player?.positionChanged()
    }

    // Separator
    Rectangle {
        width: parent.width
        height: Theme.borderWidth

        color: Theme.borderColor
    }

    // Album artwork and track information
    Row {
        width: parent.width

        spacing: Theme.spacing * 2

        Rectangle {
            id: artwork

            width: Theme.mediaArtworkSize
            height: width

            radius: Theme.radiusLarge
            color: Theme.surface

            clip: true

            // Fallback artwork
            IconImage {
                anchors.centerIn: parent

                width: 32
                height: width

                source: root.mediaIcon("music")

                visible: albumArt.status !== Image.Ready
            }

            // Actual album artwork
            Image {
                id: albumArt

                anchors.fill: parent

                source: root.player?.trackArtUrl || ""

                fillMode: Image.PreserveAspectCrop

                asynchronous: true
                smooth: true
                mipmap: true

                visible: status === Image.Ready
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            width: parent.width
                - artwork.width
                - parent.spacing

            spacing: 4

            // Track title
            Text {
                width: parent.width

                text: root.player?.trackTitle
                    || "Unknown track"

                textFormat: Text.PlainText

                color: Theme.foreground

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true

                elide: Text.ElideRight
            }

            // Artist
            Text {
                width: parent.width

                text: root.player?.trackArtist
                    || "Unknown artist"

                textFormat: Text.PlainText

                color: Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall

                elide: Text.ElideRight
            }

            // Media application
            Text {
                width: parent.width

                text: root.player?.identity || "Media player"

                textFormat: Text.PlainText

                color: Theme.success

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall

                elide: Text.ElideRight
            }
        }
    }

    // Playback progress
    Controls.Slider {
        id: seekSlider

        width: parent.width
        height: 22

        visible: root.hasProgress

        from: 0

        to: root.hasProgress
            ? root.player.length
            : 1

        value: root.hasProgress
            ? root.player.position
            : 0

        enabled: root.canSeek

        onMoved: {
            if (root.canSeek)
                root.player.position = value
        }

        background: Rectangle {
            x: seekSlider.leftPadding

            y: seekSlider.topPadding
                + (seekSlider.availableHeight - height) / 2

            width: seekSlider.availableWidth
            height: Theme.mediaProgressHeight

            radius: height / 2
            color: Theme.mediaProgressBackground

            Rectangle {
                width: parent.width
                    * seekSlider.visualPosition

                height: parent.height

                radius: parent.radius
                color: Theme.mediaAccent
            }
        }

        handle: Rectangle {
            x: seekSlider.leftPadding
                + seekSlider.visualPosition
                * (seekSlider.availableWidth - width)

            y: seekSlider.topPadding
                + (seekSlider.availableHeight - height) / 2

            implicitWidth: 12
            implicitHeight: 12

            radius: width / 2
            color: Theme.foreground

            HoverHandler {
                enabled: seekSlider.enabled

                cursorShape: seekSlider.pressed
                    ? Qt.ClosedHandCursor
                    : Qt.OpenHandCursor
            }
        }
    }

    // Playback timestamps
    Item {
        width: parent.width
        height: elapsedText.implicitHeight

        visible: root.hasProgress

        Text {
            id: elapsedText

            anchors.left: parent.left

            text: root.formatTime(seekSlider.value)

            color: Theme.muted

            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
        }

        Text {
            anchors.right: parent.right

            text: root.formatTime(root.player?.length ?? 0)

            color: Theme.muted

            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // Playback controls
    Row {
        anchors.horizontalCenter: parent.horizontalCenter

        spacing: Theme.spacing

        // Shuffle
        MediaButton {
            anchors.verticalCenter: parent.verticalCenter

            icon: "shuffle"
            selected: root.player?.shuffle ?? false

            enabled: (root.player?.canControl ?? false)
                && (root.player?.shuffleSupported ?? false)

            onClicked: {
                root.player.shuffle = !root.player.shuffle
            }
        }

        // Previous track
        MediaButton {
            anchors.verticalCenter: parent.verticalCenter

            icon: "skip-back"

            enabled: root.player?.canGoPrevious ?? false

            onClicked: root.player.previous()
        }

        // Play / pause
        MediaButton {
            anchors.verticalCenter: parent.verticalCenter

            width: Theme.mediaPlayButtonSize
            height: width

            primary: true

            icon: root.playing ? "pause" : "play"

            enabled: root.player?.canTogglePlaying ?? false

            onClicked: root.player.togglePlaying()
        }

        // Next track
        MediaButton {
            anchors.verticalCenter: parent.verticalCenter

            icon: "skip-forward"

            enabled: root.player?.canGoNext ?? false

            onClicked: root.player.next()
        }

        // Repeat
        MediaButton {
            anchors.verticalCenter: parent.verticalCenter

            icon: root.player?.loopState === MprisLoopState.Track
                ? "repeat-1"
                : "repeat"

            selected: root.player?.loopState === MprisLoopState.Track
                || root.player?.loopState === MprisLoopState.Playlist

                        enabled: (root.player?.canControl ?? false)
                            && (root.player?.loopSupported ?? false)

                        onClicked: root.toggleRepeat()
        }
    }

    // Reusable media control button
    component MediaButton: Rectangle {
        id: button

        property string icon
        property bool primary: false
        property bool selected: false
        signal clicked()

        width: Theme.mediaButtonSize
        height: width

        radius: width / 2

        color: primary
            ? (buttonMouse.containsMouse
                ? Qt.lighter(Theme.mediaAccent, 1.1)
                : Theme.mediaAccent)
            : selected
                ? Qt.rgba(
                    Theme.mediaAccent.r,
                    Theme.mediaAccent.g,
                    Theme.mediaAccent.b,
                    0.2
                )
                : (buttonMouse.containsMouse
                    ? Theme.hover
                    : "transparent")

        border.width: selected ? 1 : 0
        border.color: Theme.mediaAccent

        opacity: enabled ? 1 : 0.35

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationFast
            }
        }

        IconImage {
            anchors.centerIn: parent

            width: Theme.mediaIconSize
            height: width

            source: root.mediaIcon(button.icon)

            mipmap: true
        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent

            hoverEnabled: true

            enabled: button.enabled

            cursorShape: Qt.PointingHandCursor

            onClicked: button.clicked()
        }
    }
}
import QtQuick
import Quickshell
import Quickshell.Hyprland

import qs.src

PopupWindow {
    id: root

    // Configuration
    required property Item anchorItem

    property int popupWidth: Theme.popupWidth
    property int padding: Theme.popupPadding
    property int spacing: Theme.popupSpacing
    property bool suspendFocusGrab: false

    property alias body: content.data

    // Parent panel
    readonly property var barWindow: anchorItem.QsWindow.window

    // Position beside the panel
    anchor.window: root.barWindow

    anchor.rect.x: root.barWindow
        ? root.barWindow.width - 1
        : 0

    anchor.rect.y: Math.round(root.anchorItem.y + root.anchorItem.height / 2)
    anchor.rect.width: 1
    anchor.rect.height: 1

    anchor.edges: Edges.Right | Edges.Top
    anchor.gravity: Edges.Right | Edges.Top

    anchor.adjustment: PopupAdjustment.SlideY
        | PopupAdjustment.ResizeX
        | PopupAdjustment.ResizeY

    implicitWidth: popupWidth + Theme.popupOffset
    implicitHeight: content.implicitHeight + padding * 2

    visible: false
    grabFocus: false

    color: "transparent"

    // Let clicks outside request an animated close.
    HyprlandFocusGrab {
        id: focusGrab

        windows: [root, root.barWindow]

        active: root.backingWindowVisible
            && !root.suspendFocusGrab

        onCleared: {
            if (!root.suspendFocusGrab)
                root.close()
        }
    }

    function toggle() {
        if (visible)
            close()
        else
            visible = true
    }

    function close() {
        if (!visible || closingAnimation.running)
            return

        openingAnimation.stop()
        closingAnimation.start()
    }

    Connections {
        target: root

        function onBackingWindowVisibleChanged() {
            if (root.backingWindowVisible) {
                background.forceActiveFocus()
                openingAnimation.restart()
            } else {
                openingAnimation.stop()
                closingAnimation.stop()
                background.scale = Theme.popupInitialScale
                background.opacity = 0
            }
        }
    }

    Rectangle {
        id: background

        anchors.fill: parent
        anchors.leftMargin: Theme.popupOffset

        color: Theme.popupBackground
        radius: Theme.popupRadius

        border.color: Theme.borderColor
        border.width: Theme.borderWidth

        antialiasing: true

        // Expand upwards from the applet and collapse back towards it.
        transformOrigin: Item.BottomLeft
        scale: Theme.popupInitialScale
        opacity: 0
        focus: true

        Shortcut {
            sequence: "Escape"
            context: Qt.ApplicationShortcut
            enabled: root.visible && focusGrab.active
                && !closingAnimation.running

            onActivated: root.close()
        }

        Column {
            id: content

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right

                margins: root.padding
            }

            spacing: root.spacing
        }
    }

    // Opening animation
    ParallelAnimation {
        id: openingAnimation

        NumberAnimation {
            target: background
            property: "scale"
            from: Theme.popupInitialScale
            to: 1
            duration: Theme.popupAnimationDuration
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: background
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.popupFadeDuration
            easing.type: Easing.OutQuad
        }
    }

    // Closing animation: keep the window visible until it finishes.
    ParallelAnimation {
        id: closingAnimation

        NumberAnimation {
            target: background
            property: "scale"
            to: Theme.popupInitialScale
            duration: Theme.popupAnimationDuration
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: background
            property: "opacity"
            to: 0
            duration: Theme.popupFadeDuration
            easing.type: Easing.InQuad
        }

        onFinished: root.visible = false
    }
}

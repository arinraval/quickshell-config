import QtQuick
import Quickshell

import qs.src

PopupWindow {
    id: root

    // Configuration
    required property Item anchorItem

    property int popupWidth: Theme.popupWidth
    property int padding: Theme.popupPadding
    property int spacing: Theme.popupSpacing

    property alias body: content.data

    // Parent panel
    readonly property var barWindow: anchorItem.QsWindow.window

    // Position beside the panel
    anchor.window: root.barWindow

    anchor.rect.x: root.barWindow
        ? root.barWindow.width - 1
        : 0

    anchor.rect.y: root.anchorItem.y
    anchor.rect.width: 1
    anchor.rect.height: 1

    anchor.edges: Edges.Right | Edges.Top
    anchor.gravity: Edges.Right | Edges.Bottom

    anchor.adjustment: PopupAdjustment.SlideY
        | PopupAdjustment.ResizeX
        | PopupAdjustment.ResizeY

    implicitWidth: popupWidth + Theme.popupOffset
    implicitHeight: content.implicitHeight + padding * 2

    visible: false
    grabFocus: true

    color: "transparent"

    function toggle() {
        visible = !visible
    }

    function close() {
        visible = false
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

        transformOrigin: Item.TopLeft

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
}
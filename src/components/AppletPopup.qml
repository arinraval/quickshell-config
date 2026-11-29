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

    // Positioning
    anchor.item: root.anchorItem
    anchor.edges: Edges.Right
    anchor.gravity: Edges.Right
    anchor.margins.right: Theme.popupOffset

    implicitWidth: popupWidth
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
        anchors.fill: parent

        color: Theme.popupBackground
        radius: Theme.popupRadius

        border.color: Theme.borderColor
        border.width: Theme.borderWidth

        antialiasing: true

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
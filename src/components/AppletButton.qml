import QtQuick
import Quickshell
import Quickshell.Widgets

import qs.src

Rectangle {
    id: root

    // Configuration
    property url iconSource
    property string label: ""
    property color labelColor: Theme.foreground

    property int iconSize: Theme.appletIconSize
    property int itemSize: Theme.appletSize
    property bool active: false
    property bool scrollEnabled: false

    readonly property bool hovered: mouse.containsMouse

    // Signals
    signal clicked()
    signal middleClicked()
    signal rightClicked()
    signal scrolled(int delta)

    // Geometry
    implicitWidth: itemSize

    implicitHeight: Math.max(
        itemSize,
        content.implicitHeight + Theme.appletPadding * 2
    )

    radius: width / 2

    color: hovered || active
        ? Theme.appletHoverColor
        : "transparent"

    antialiasing: true

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationFast
            easing.type: Easing.OutCubic
        }
    }

    // Content
    Column {
        id: content

        anchors.centerIn: parent
        spacing: 0

        IconImage {
            anchors.horizontalCenter: parent.horizontalCenter

            width: root.iconSize
            height: width

            source: root.iconSource
            mipmap: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            visible: root.label !== ""
            text: root.label

            color: root.labelColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeTiny
        }
    }

    // Mouse interaction
    MouseArea {
        id: mouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        acceptedButtons: Qt.LeftButton
            | Qt.MiddleButton
            | Qt.RightButton

        onClicked: event => {
            switch (event.button) {
                case Qt.LeftButton:
                    root.clicked()
                    break

                case Qt.MiddleButton:
                    root.middleClicked()
                    break

                case Qt.RightButton:
                    root.rightClicked()
                    break
            }
        }

        onWheel: wheel => {
            wheel.accepted = root.scrollEnabled

            if (root.scrollEnabled)
                root.scrolled(wheel.angleDelta.y)
        }
    }
}
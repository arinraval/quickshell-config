import QtQuick
import qs.src

Rectangle {
    id: control

    property string text: ""
    signal clicked()

    width: 32
    height: 32

    radius: Theme.radiusSmall

    color: controlMouse.containsMouse
        ? Theme.hover
        : Theme.surface

    Text {
        anchors.centerIn: parent

        text: control.text
        color: Theme.foreground

        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        id: controlMouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: control.clicked()
    }
}
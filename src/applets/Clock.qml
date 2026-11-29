import Quickshell
import QtQuick

Rectangle {
    id: clockButton

    width: 40
    height: 78
    radius: width / 2

    color: mouse.containsMouse
        ? "#26ffffff"
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH")

            color: "#cdd6f4"
            font.pixelSize: 18
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "mm")

            color: "#cdd6f4"
            font.pixelSize: 18
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: Qt.formatDateTime(clock.date, "ddd")
                 + "\n"
                 + Qt.formatDateTime(clock.date, "dd/MM")

            horizontalAlignment: Text.AlignHCenter

            color: "#a6adc8"
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
    }
}
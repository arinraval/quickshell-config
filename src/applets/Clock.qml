import Quickshell
import QtQuick

import qs.src
import qs.src.components

Rectangle {
    id: clockButton

    property var displayedMonth: new Date()

    readonly property int firstWeekday:
        (new Date(displayedMonth.getFullYear(),
                  displayedMonth.getMonth(), 1).getDay() + 6) % 7

    readonly property int daysInMonth:
        new Date(displayedMonth.getFullYear(),
                 displayedMonth.getMonth() + 1, 0).getDate()

    function changeMonth(delta) {
        displayedMonth = new Date(displayedMonth.getFullYear(),
                                  displayedMonth.getMonth() + delta, 1)
    }

    function resetMonth() {
        displayedMonth = new Date(clock.date.getFullYear(),
                                  clock.date.getMonth(), 1)
    }

    width: 40
    height: 78
    radius: width / 2

    color: mouse.containsMouse || calendarPopup.visible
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

            text: Qt.formatDateTime(clock.date, "ddd\ndd/MM")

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

        onClicked: {
            if (!calendarPopup.visible)
                clockButton.resetMonth()

            calendarPopup.toggle()
        }
    }

    AppletPopup {
        id: calendarPopup

        anchorItem: clockButton
        popupWidth: 320

        body: [
            Row {
                width: parent.width
                spacing: Theme.spacing

                CalendarControl {
                    text: "‹"
                    onClicked: clockButton.changeMonth(-1)
                }

                Text {
                    width: parent.width - 64 - parent.spacing * 2
                    height: 32
                    text: Qt.formatDate(clockButton.displayedMonth, "MMMM yyyy")
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    elide: Text.ElideRight
                }

                CalendarControl {
                    text: "›"
                    onClicked: clockButton.changeMonth(1)
                }
            },

            Grid {
                id: weekdays
                width: parent.width
                columns: 7
                spacing: 2

                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                    delegate: Text {
                        required property string modelData

                        width: Math.floor((weekdays.width - 6 * weekdays.spacing) / 7)
                        height: 24
                        text: modelData
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            },

            Grid {
                id: days
                width: parent.width
                columns: 7
                spacing: 2

                Repeater {
                    model: Math.ceil((clockButton.firstWeekday
                        + clockButton.daysInMonth) / 7) * 7

                    delegate: Rectangle {
                        id: dayCell

                        required property int index

                        readonly property var dayDate: new Date(
                            clockButton.displayedMonth.getFullYear(),
                            clockButton.displayedMonth.getMonth(),
                            index - clockButton.firstWeekday + 1
                        )

                        readonly property bool inMonth:
                            dayDate.getMonth() === clockButton.displayedMonth.getMonth()

                        readonly property bool isToday:
                            dayDate.getFullYear() === clock.date.getFullYear()
                            && dayDate.getMonth() === clock.date.getMonth()
                            && dayDate.getDate() === clock.date.getDate()

                        width: Math.floor((days.width - 6 * days.spacing) / 7)
                        height: 32
                        radius: Theme.radiusSmall
                        color: isToday ? Theme.accent : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: dayCell.dayDate.getDate()
                            color: dayCell.isToday
                                ? Theme.background
                                : dayCell.inMonth
                                    ? Theme.foreground
                                    : Theme.muted
                            opacity: dayCell.inMonth || dayCell.isToday ? 1 : 0.5
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: dayCell.isToday
                        }
                    }
                }
            },

            Rectangle {
                width: parent.width
                height: Theme.borderWidth
                color: Theme.borderColor
            },

            CalendarControl {
                width: parent.width
                text: "Today"
                onClicked: clockButton.resetMonth()
            }
        ]
    }

    component CalendarControl: Rectangle {
        id: control

        property string text: ""
        signal clicked()

        width: 32
        height: 32
        radius: Theme.radiusSmall
        color: controlMouse.containsMouse ? Theme.hover : Theme.surface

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
} //

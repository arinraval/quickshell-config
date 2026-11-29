import QtQuick

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower

import qs.src

Rectangle {
    id: root

    // Battery device
    readonly property UPowerDevice battery: {
        const devices = UPower.devices.values

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].isLaptopBattery && devices[i].isPresent)
                return devices[i]
        }

        return null
    }

    readonly property bool available: battery?.ready ?? false
    readonly property real level: battery?.percentage ?? 0

    readonly property int percentage: Math.round(level * 100)

    readonly property bool charging:
        battery?.state === UPowerDeviceState.Charging

    readonly property bool fullyCharged:
        battery?.state === UPowerDeviceState.FullyCharged

    // Battery status colour
    readonly property color statusColor: {
        if (!available)
            return Theme.muted

        if (charging || fullyCharged)
            return Theme.batteryChargingColor

        if (level <= Theme.batteryCriticalThreshold)
            return Theme.batteryCriticalColor

        if (level <= Theme.batteryLowThreshold)
            return Theme.batteryLowColor

        return Theme.foreground
    }

    // Format remaining time
    function formatTime(seconds) {
        if (seconds <= 0)
            return "Estimating..."

        const minutes = Math.floor(seconds / 60)
        const hours = Math.floor(minutes / 60)

        return hours > 0
            ? hours + "h " + (minutes % 60) + "m"
            : minutes + "m"
    }

    // Applet appearance
    implicitWidth: Theme.batteryItemSize
    implicitHeight: Theme.batteryItemSize

    radius: width / 2

    color: mouse.containsMouse || batteryPopup.visible
        ? Theme.highlight
        : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationFast
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        IconImage {
            anchors.horizontalCenter: parent.horizontalCenter

            width: Theme.batteryIconSize
            height: width

            source: Quickshell.iconPath(
                root.battery?.iconName || "battery-missing",
                "battery"
            )

            mipmap: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: root.available
                ? root.percentage + "%"
                : "N/A"

            color: root.statusColor

            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeTiny
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true

        cursorShape: Qt.PointingHandCursor

        onClicked: batteryPopup.visible = !batteryPopup.visible
    }

    // Battery popup
    PopupWindow {
        id: batteryPopup

        anchor.item: root
        anchor.edges: Edges.Right
        anchor.gravity: Edges.Right
        anchor.margins.right: Theme.padding

        implicitWidth: Theme.batteryPopupWidth
        implicitHeight: content.implicitHeight + Theme.padding * 4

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
                id: content

                anchors.fill: parent
                anchors.margins: Theme.padding * 2

                spacing: Theme.spacing

                Text {
                    text: "Battery"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                }

                Text {
                    text: root.available
                        ? root.percentage + "%"
                        : "N/A"

                    color: root.statusColor

                    font.family: Theme.fontFamily
                    font.pixelSize: 28
                    font.bold: true
                }

                // Battery level bar
                Rectangle {
                    width: parent.width
                    height: 8

                    radius: height / 2
                    color: Theme.surface

                    Rectangle {
                        width: parent.width
                            * Math.max(0, Math.min(1, root.level))

                        height: parent.height
                        radius: parent.radius

                        color: root.statusColor

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.animationNormal
                            }
                        }
                    }
                }

                Text {
                    text: root.available
                        ? UPowerDeviceState.toString(root.battery.state)
                        : "No battery detected"

                    color: root.statusColor

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }

                // Separator
                Rectangle {
                    width: parent.width
                    height: Theme.borderWidth
                    color: Theme.borderColor
                }

                StatRow {
                    visible: root.available && !root.fullyCharged

                    label: root.charging
                        ? "Time until full"
                        : "Time remaining"

                    value: root.formatTime(
                        root.charging
                            ? root.battery?.timeToFull ?? 0
                            : root.battery?.timeToEmpty ?? 0
                    )
                }

                StatRow {
                    label: root.charging
                        ? "Charge rate"
                        : "Discharge rate"

                    value: root.available
                        ? Math.abs(root.battery.changeRate).toFixed(1) + " W"
                        : "N/A"
                }

                StatRow {
                    label: "Battery health"

                    value: root.battery?.healthSupported
                        ? (root.battery.healthPercentage * 100).toFixed(1) + "%"
                        : "N/A"
                }

                StatRow {
                    label: "Capacity"

                    value: root.available
                        ? root.battery.energyCapacity.toFixed(1) + " Wh"
                        : "N/A"
                }
            }
        }
    }

    // Reusable statistics row
    component StatRow: Item {
        property string label
        property string value

        width: parent.width
        implicitHeight: Math.max(labelText.height, valueText.height)

        Text {
            id: labelText

            anchors.left: parent.left

            text: parent.label

            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        Text {
            id: valueText

            anchors.right: parent.right

            text: parent.value

            color: Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
}
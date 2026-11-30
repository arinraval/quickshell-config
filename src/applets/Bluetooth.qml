import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Bluetooth as BT

import qs.src
import qs.src.components

AppletButton {
    id: root

    // Bluetooth adapter and devices
    readonly property BT.BluetoothAdapter adapter:
        BT.Bluetooth.defaultAdapter

    readonly property bool bluetoothEnabled:
        adapter?.enabled ?? false

    readonly property bool discovering:
        adapter?.discovering ?? false

    readonly property var devices:
        adapter?.devices.values ?? []

    readonly property var pairedDevices: devices.filter(
        device => device.paired || device.connected
    ).sort((a, b) => Number(b.connected) - Number(a.connected)
        || a.name.localeCompare(b.name))

    readonly property var availableDevices: devices.filter(
    device => !device.paired
        && !device.connected
        && device.deviceName
).sort((a, b) => a.deviceName.localeCompare(b.deviceName))

    readonly property bool deviceConnected: devices.some(
        device => device.connected
    )

    // Device discovery
    property BT.BluetoothAdapter scanAdapter: null

    function startScan() {
        if (!bluetoothEnabled || !adapter || discovering)
            return

        scanAdapter = adapter
        scanAdapter.discovering = true
        scanTimer.restart()
    }

    function stopScan() {
        scanTimer.stop()

        if (scanAdapter) {
            scanAdapter.discovering = false
            scanAdapter = null
        }
    }

    onBluetoothEnabledChanged: {
        if (!bluetoothEnabled && scanAdapter)
            stopScan()
    }

    Timer {
        id: scanTimer

        interval: 30000
        repeat: false

        onTriggered: root.stopScan()
    }

    Component.onDestruction: {
        if (scanAdapter)
            scanAdapter.discovering = false
    }

    // Dynamic icon
    readonly property url bluetoothIcon: {
        const path = "../../icons/bluetooth/"

        if (!bluetoothEnabled)
            return Qt.resolvedUrl(path + "bluetooth-off.svg")

        if (discovering)
            return Qt.resolvedUrl(path + "bluetooth-searching.svg")

        if (deviceConnected)
            return Qt.resolvedUrl(path + "bluetooth-connected.svg")

        return Qt.resolvedUrl(path + "bluetooth.svg")
    }

    // Bluetooth device icons
    function deviceIcon(device) {
        const path = "../../icons/bluetooth/devices/"

        const icons = {
            "audio-headphones": "headphones",
            "audio-headset": "headset",
            "audio-card": "speaker",
            "audio-speakers": "speaker",
            "input-mouse": "mouse",
            "input-keyboard": "keyboard",
            "input-gaming": "controller",
            "phone": "smartphone",
            "computer": "computer",
            "video-display": "tv",
            "audio-video": "tv"
        }

        const icon = icons[device.icon]
        const name = (device.deviceName || device.name || "").toLowerCase()

        if (/\btv\b|television|bravia|smarttv/.test(name))
            return Qt.resolvedUrl(path + "tv.svg")

        return icon
            ? Qt.resolvedUrl(path + icon + ".svg")
            : Qt.resolvedUrl("../../icons/bluetooth/bluetooth.svg")
    }

    // Device connection management
    function activateDevice(device) {
        if (device.pairing || device.blocked)
            return

        if (device.connected)
            device.disconnect()
        else if (device.paired)
            device.connect()
        else
            device.pair()
    }

    // Applet configuration
    iconSource: root.bluetoothIcon

    iconSize: Theme.bluetoothIconSize
    itemSize: Theme.bluetoothItemSize

    active: bluetoothPopup.visible

    onClicked: bluetoothPopup.toggle()

    // Bluetooth popup
    AppletPopup {
        id: bluetoothPopup

        anchorItem: root
        popupWidth: Theme.bluetoothPopupWidth

        onVisibleChanged: {
            if (!visible)
                root.stopScan()
        }

        body: [
            // Header and Bluetooth switch
            Item {
                width: parent.width
                height: bluetoothSwitch.implicitHeight

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Bluetooth"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                }

                Controls.Switch {
                    id: bluetoothSwitch

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    enabled: root.adapter !== null
                    checked: root.bluetoothEnabled

                    onToggled: {
                        if (!root.adapter)
                            return

                        if (!checked)
                            root.stopScan()

                        root.adapter.enabled = checked
                    }

                    HoverHandler {
                        enabled: bluetoothSwitch.enabled
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            },

            // Connection status
            Text {
                width: parent.width

                text: !root.adapter
                    ? "No Bluetooth adapter detected"
                    : !root.bluetoothEnabled
                    ? "Bluetooth disabled"
                    : root.deviceConnected
                    ? "Device connected"
                    : "No devices connected"

                color: root.bluetoothEnabled && root.deviceConnected
                    ? Theme.success
                    : Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                wrapMode: Text.WordWrap
            },

            // Separator
            Rectangle {
                visible: root.bluetoothEnabled

                width: parent.width
                height: Theme.borderWidth

                color: Theme.borderColor
            },

            // Paired devices
            Text {
                visible: root.bluetoothEnabled

                text: "Paired devices"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            },

            DeviceList {
                visible: root.bluetoothEnabled && count > 0

                model: root.pairedDevices
            },

            Text {
                visible: root.bluetoothEnabled
                    && root.pairedDevices.length === 0

                text: "No paired devices"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            },

            // Separator
            Rectangle {
                visible: root.bluetoothEnabled

                width: parent.width
                height: Theme.borderWidth

                color: Theme.borderColor
            },

            // Available devices and scan button
            Item {
                visible: root.bluetoothEnabled

                width: parent.width
                height: scanButton.implicitHeight

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Available devices"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }

                Controls.Button {
                    id: scanButton

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    text: root.scanAdapter ? "Stop" : "Scan"

                    enabled: root.bluetoothEnabled
                        && (root.scanAdapter !== null
                            || !root.discovering)

                    onClicked: {
                        if (root.scanAdapter)
                            root.stopScan()
                        else
                            root.startScan()
                    }

                    HoverHandler {
                        enabled: scanButton.enabled
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            },

            DeviceList {
                visible: root.bluetoothEnabled && count > 0

                model: root.availableDevices
            },

            Text {
                visible: root.bluetoothEnabled
                    && root.availableDevices.length === 0

                text: root.discovering
                    ? "Scanning for devices..."
                    : "No devices found"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }
        ]
    }

    // Reusable device list
    component DeviceList: ListView {
        width: parent.width

        height: Math.min(
            contentHeight,
            Theme.bluetoothListHeight
        )

        clip: true
        spacing: Theme.spacing

        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            id: deviceRow

            required property var modelData

            readonly property var device: modelData

            readonly property bool busy:
                device.pairing
                || device.state === BT.BluetoothDeviceState.Connecting
                || device.state === BT.BluetoothDeviceState.Disconnecting

            width: ListView.view.width
            height: Theme.bluetoothRowHeight

            radius: Theme.radiusSmall

            color: deviceMouse.containsMouse
                ? Theme.hover
                : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Theme.animationFast
                }
            }

            Row {
                anchors.fill: parent
                anchors.margins: Theme.padding

                spacing: Theme.spacing

                // Device icon
                IconImage {
                    anchors.verticalCenter: parent.verticalCenter

                    width: Theme.bluetoothIconSize
                    height: width

                    source: root.deviceIcon(deviceRow.device)
                }

                // Device name
                Text {
                    anchors.verticalCenter: parent.verticalCenter

                    width: Math.max(
                        0,
                        parent.width
                            - Theme.bluetoothIconSize
                            - statusText.width
                            - parent.spacing * 2
                    )

                    text: deviceRow.device.deviceName
                        || deviceRow.device.name
                        || deviceRow.device.address

                    textFormat: Text.PlainText

                    color: deviceRow.device.connected
                        ? Theme.success
                        : Theme.foreground

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize

                    elide: Text.ElideRight
                }

                // Device status
                Text {
                    id: statusText

                    anchors.verticalCenter: parent.verticalCenter

                    text: {
                        const device = deviceRow.device

                        if (device.blocked)
                            return "Blocked"

                        if (device.pairing)
                            return "Pairing..."

                        if (deviceRow.busy)
                            return "..."

                        if (device.connected)
                            return device.batteryAvailable
                                ? "Connected · "
                                    + Math.round(device.battery * 100)
                                    + "%"
                                : "Connected"

                        return device.paired
                            ? "Connect"
                            : "Pair"
                    }

                    color: deviceRow.device.connected
                        ? Theme.success
                        : Theme.muted

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            MouseArea {
                id: deviceMouse

                anchors.fill: parent
                hoverEnabled: true

                enabled: !deviceRow.busy
                    && !deviceRow.device.blocked

                cursorShape: Qt.PointingHandCursor

                onClicked: root.activateDevice(deviceRow.device)
            }
        }
    }
}
import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Networking as NM

import qs.src
import qs.src.components

AppletButton {
    id: root

    // Network devices
    readonly property var wifiDevice:
        NM.Networking.devices.values.find(
            device => device.type === NM.DeviceType.Wifi
        ) ?? null

    readonly property var wiredDevice:
        NM.Networking.devices.values.find(
            device => device.type === NM.DeviceType.Wired
                && device.connected
        ) ?? null

    readonly property var activeWifi:
        wifiDevice?.networks.values.find(
            network => network.connected
        ) ?? null

    readonly property bool wifiEnabled:
        NM.Networking.wifiEnabled

    readonly property bool ethernetConnected:
        wiredDevice !== null

    // Connection management
    property var selectedNetwork: null
    property bool passwordRequired: false
    property string errorMessage: ""

    function signalIcon(strength) {
        if (strength >= 0.8)
            return "network-wireless-signal-excellent-symbolic"
        if (strength >= 0.6)
            return "network-wireless-signal-good-symbolic"
        if (strength >= 0.4)
            return "network-wireless-signal-ok-symbolic"
        if (strength >= 0.2)
            return "network-wireless-signal-weak-symbolic"

        return "network-wireless-signal-none-symbolic"
    }

    readonly property string networkIcon: {
        if (ethernetConnected)
            return "network-wired"

        if (!wifiEnabled)
            return "network-wireless-disabled"

        if (activeWifi)
            return signalIcon(activeWifi.signalStrength)

        return "network-wireless-offline"
    }

    function connectNetwork(network) {
        errorMessage = ""
        passwordRequired = false
        passwordField.clear()

        selectedNetwork = network

        if (network.connected) {
            network.device.disconnect()
            selectedNetwork = null
        } else {
            network.connect()
        }
    }

    function submitPassword() {
        if (!selectedNetwork || passwordField.text.length === 0)
            return

        selectedNetwork.connectWithPsk(passwordField.text)

        passwordField.clear()
        passwordRequired = false
        errorMessage = ""
    }

    // Monitor connection attempts
    Connections {
        target: root.selectedNetwork

        function onConnectionFailed(reason) {
            if (reason === NM.ConnectionFailReason.NoSecrets) {
                const security = root.selectedNetwork.security

                if (security === NM.WifiSecurityType.WpaPsk
                    || security === NM.WifiSecurityType.Wpa2Psk
                    || security === NM.WifiSecurityType.Sae) {

                    root.passwordRequired = true
                    root.errorMessage = "Enter the network password"
                } else {
                    root.errorMessage =
                        "Unsupported authentication method"
                }
            } else {
                root.errorMessage =
                    NM.ConnectionFailReason.toString(reason)
            }
        }

        function onConnectedChanged() {
            if (root.selectedNetwork?.connected) {
                root.passwordRequired = false
                root.errorMessage = ""
                passwordField.clear()
            }
        }
    }

    // Scan only when popup is open
    Binding {
        target: root.wifiDevice
        property: "scannerEnabled"

        when: root.wifiDevice !== null

        value: networkPopup.visible && root.wifiEnabled
    }

    // Applet configuration
    iconSource: Quickshell.iconPath(root.networkIcon)

    iconSize: Theme.networkIconSize
    itemSize: Theme.networkItemSize

    active: networkPopup.visible

    onClicked: networkPopup.toggle()

    // Network popup
    AppletPopup {
        id: networkPopup

        anchorItem: root
        popupWidth: Theme.networkPopupWidth

        onVisibleChanged: {
            if (!visible) {
                passwordField.clear()
                root.passwordRequired = false
                root.selectedNetwork = null
                root.errorMessage = ""
            }
        }

        body: [
            // Header
            Row {
                width: parent.width

                Text {
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Network"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                }
            },

            // Wi-Fi switch
            Item {
                width: parent.width
                height: wifiSwitch.implicitHeight

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Wi-Fi"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }

                Controls.Switch {
                    id: wifiSwitch

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    checked: root.wifiEnabled
                    enabled: NM.Networking.wifiHardwareEnabled

                    onToggled: NM.Networking.wifiEnabled = checked

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                        enabled: wifiSwitch.enabled
                    }
                }
            },

            // Current connection
            Text {
                width: parent.width

                text: {
                    if (root.ethernetConnected)
                        return "Ethernet connected"

                    if (root.activeWifi)
                        return root.activeWifi.name
                            + " · "
                            + Math.round(
                                root.activeWifi.signalStrength * 100
                            )
                            + "%"

                    return "Disconnected"
                }

                textFormat: Text.PlainText

                color: root.activeWifi || root.ethernetConnected
                    ? Theme.success
                    : Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                elide: Text.ElideRight
            },

            // Separator
            Rectangle {
                width: parent.width
                height: Theme.borderWidth
                color: Theme.borderColor
            },

            Text {
                visible: root.wifiEnabled

                text: "Available networks"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            },

            // Available Wi-Fi networks
            ListView {
                id: networkList

                width: parent.width
                height: Math.min(
                    contentHeight,
                    Theme.networkListHeight
                )

                visible: root.wifiEnabled

                clip: true
                spacing: Theme.spacing

                model: root.wifiEnabled && root.wifiDevice
                    ? root.wifiDevice.networks
                    : null

                delegate: Rectangle {
                    id: networkRow

                    required property var modelData

                    width: ListView.view.width
                    height: Theme.networkRowHeight

                    radius: Theme.radiusSmall

                    color: networkMouse.containsMouse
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

                        IconImage {
                            anchors.verticalCenter: parent.verticalCenter

                            width: Theme.networkIconSize
                            height: width

                            source: Quickshell.iconPath(
                                root.signalIcon(
                                    networkRow.modelData.signalStrength
                                )
                            )
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter

                            width: Math.max(
                                0,
                                parent.width
                                    - Theme.networkIconSize
                                    - statusText.width
                                    - parent.spacing * 2
                            )

                            text: networkRow.modelData.name
                            textFormat: Text.PlainText

                            color: networkRow.modelData.connected
                                ? Theme.success
                                : Theme.foreground

                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize

                            elide: Text.ElideRight
                        }

                        Text {
                            id: statusText

                            anchors.verticalCenter: parent.verticalCenter

                            text: {
                                if (networkRow.modelData.connected)
                                    return "Connected"

                                if (networkRow.modelData.stateChanging)
                                    return "..."

                                if (networkRow.modelData.known)
                                    return "Saved"

                                if (networkRow.modelData.security
                                    !== NM.WifiSecurityType.Open)
                                    return "Secured"

                                return "Open"
                            }

                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    MouseArea {
                        id: networkMouse

                        anchors.fill: parent
                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        enabled: !networkRow.modelData.stateChanging

                        onClicked:
                            root.connectNetwork(networkRow.modelData)
                    }
                }
            },

            Text {
                visible: root.wifiEnabled && networkList.count === 0

                text: root.wifiDevice
                    ? "Scanning for networks..."
                    : "No Wi-Fi adapter detected"

                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            },

            // Password entry
            Text {
                width: parent.width

                visible: root.passwordRequired

                text: "Password for "
                    + (root.selectedNetwork?.name ?? "")

                textFormat: Text.PlainText

                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                elide: Text.ElideRight
            },

            Controls.TextField {
                id: passwordField

                width: parent.width
                visible: root.passwordRequired

                placeholderText: "Password"
                echoMode: TextInput.Password

                color: Theme.foreground

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                onAccepted: root.submitPassword()

                background: Rectangle {
                    color: Theme.surface
                    radius: Theme.radiusSmall
                    border.color: Theme.borderColor
                    border.width: Theme.borderWidth
                }
            },

            Controls.Button {
                width: parent.width
                visible: root.passwordRequired

                text: "Connect"

                enabled: passwordField.text.length > 0

                onClicked: root.submitPassword()
            },

            // Connection errors
            Text {
                width: parent.width

                visible: root.errorMessage !== ""
                text: root.errorMessage

                color: Theme.warning

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall

                wrapMode: Text.WordWrap
            }
        ]
    }
}
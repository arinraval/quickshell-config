import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets

import qs.src
import qs.src.components

AppletButton {
    id: root

    required property var daemon

    // Dynamic notification icon
    readonly property url notificationIcon: {
        const path = "../../icons/notifications/"

        if (daemon.doNotDisturb)
            return Qt.resolvedUrl(path + "bell-off.svg")

        if (daemon.unreadCount > 0)
            return Qt.resolvedUrl(path + "bell-ring.svg")

        return Qt.resolvedUrl(path + "bell.svg")
    }

    // Applet configuration
    iconSource: root.notificationIcon

    iconSize: Theme.notificationIconSize
    itemSize: Theme.notificationItemSize

    label: daemon.unreadCount > 99
        ? "99+"
        : daemon.unreadCount > 0
        ? String(daemon.unreadCount)
        : ""

    labelColor: Theme.notificationUnreadColor

    active: notificationPopup.visible

    onClicked: notificationPopup.toggle()

    // Notification centre
    AppletPopup {
        id: notificationPopup

        anchorItem: root
        popupWidth: Theme.notificationPopupWidth

        suspendFocusGrab: notificationTray.menuOpen

        body: [
            // Header
            Item {
                width: parent.width
                height: Math.max(
                    titleText.implicitHeight,
                    clearButton.implicitHeight
                )

                Text {
                    id: titleText

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Notifications"

                    color: Theme.foreground

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                }

                Controls.Button {
                    id: clearButton

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Clear all"

                    enabled: root.daemon.history.length > 0

                    onClicked: root.daemon.clearAll()

                    HoverHandler {
                        enabled: clearButton.enabled
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            },

            // Do Not Disturb
            Item {
                width: parent.width
                height: dndSwitch.implicitHeight

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    text: "Do Not Disturb"

                    color: Theme.foreground

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }

                Controls.Switch {
                    id: dndSwitch

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    checked: root.daemon.doNotDisturb

                    onToggled:
                        root.daemon.doNotDisturb = checked

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            },

            // Separator
            Rectangle {
                width: parent.width
                height: Theme.borderWidth

                color: Theme.borderColor
            },

            // Empty notification centre
            Column {
                width: parent.width
                spacing: Theme.spacing

                visible: root.daemon.history.length === 0

                IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter

                    width: 36
                    height: width

                    source: Qt.resolvedUrl(
                        "../../icons/notifications/bell.svg"
                    )

                    opacity: 0.5
                }

                Text {
                    width: parent.width

                    text: "No notifications"
                    horizontalAlignment: Text.AlignHCenter

                    color: Theme.muted

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            },

            // Notification history
            Flickable {
                id: historyView

                width: parent.width

                height: Math.min(
                    contentHeight,
                    Theme.notificationListHeight
                )

                contentWidth: width
                contentHeight: notificationColumn.implicitHeight

                visible: root.daemon.history.length > 0

                clip: true

                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: notificationColumn

                    width: historyView.width
                    spacing: Theme.spacing

                    Repeater {
                        model: root.daemon.history

                        delegate: NotificationCard {
                            required property var modelData

                            width: notificationColumn.width

                            notification: modelData
                        }
                    }
                }
            },

            // System tray
            Column {
                width: parent.width
                spacing: Theme.popupSpacing

                visible: notificationTray.itemCount > 0

                Rectangle {
                    width: parent.width
                    height: Theme.borderWidth

                    color: Theme.borderColor
                }

                Text {
                    text: "System tray"

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }

                SystemTray {
                    id: notificationTray

                    width: parent.width
                    horizontal: true
                }
            }
        ]
    }
}
import QtQuick
import QtQuick.Controls as Controls

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.src

Rectangle {
    id: root

    property Notification notification: null
    property bool compact: false

    implicitHeight: content.implicitHeight
        + Theme.notificationCardPadding * 2

    height: implicitHeight

    radius: Theme.radiusLarge
    color: Theme.notificationCardColor

    border.width: Theme.borderWidth

    border.color: notification?.urgency === NotificationUrgency.Critical
        ? Theme.error
        : Theme.borderColor

    antialiasing: true

    // Resolve application icon
    function appIcon() {
        const icon = notification?.appIcon || ""

        if (icon === "")
            return Qt.resolvedUrl(
                "../../icons/notifications/bell.svg"
            )

        if (icon.startsWith("/") || icon.includes("://")
            || icon.startsWith("file:"))
            return icon

        return Quickshell.iconPath(icon, "dialog-information")
    }

    Column {
        id: content

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right

            margins: Theme.notificationCardPadding
        }

        spacing: Theme.spacing

        // Application name and dismiss button
        Row {
            width: parent.width
            spacing: Theme.spacing

            IconImage {
                id: applicationIcon

                anchors.verticalCenter: parent.verticalCenter

                width: Theme.notificationAppIconSize
                height: width

                source: root.appIcon()

                mipmap: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                width: Math.max(
                    0,
                    parent.width
                        - applicationIcon.width
                        - dismissButton.width
                        - parent.spacing * 2
                )

                text: root.notification?.appName
                    || "Notification"

                textFormat: Text.PlainText

                color: Theme.muted

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall

                elide: Text.ElideRight
            }

            // Dismiss notification
            Rectangle {
                id: dismissButton

                width: 24
                height: width

                radius: width / 2

                color: dismissMouse.containsMouse
                    ? Theme.hover
                    : "transparent"

                IconImage {
                    anchors.centerIn: parent

                    width: 16
                    height: width

                    source: Qt.resolvedUrl(
                        "../../icons/notifications/x.svg"
                    )
                }

                MouseArea {
                    id: dismissMouse

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.notification?.dismiss()
                }
            }
        }

        // Notification title
        Text {
            width: parent.width

            visible: text !== ""

            text: root.notification?.summary || ""
            textFormat: Text.PlainText

            color: Theme.foreground

            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true

            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        // Notification body
        Text {
            width: parent.width

            visible: text !== ""

            text: root.notification?.body || ""
            textFormat: Text.PlainText

            color: Theme.foreground

            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize

            wrapMode: Text.Wrap

            maximumLineCount: root.compact ? 4 : 12
            elide: Text.ElideRight
        }

        // Application-provided actions
        Flow {
            width: parent.width
            spacing: Theme.spacing

            visible: actionRepeater.count > 0

            Repeater {
                id: actionRepeater

                model: root.notification?.actions ?? []

                delegate: Controls.Button {
                    id: actionButton

                    required property var modelData

                    text: modelData.text || "Open"

                    width: Math.min(
                        implicitWidth,
                        content.width
                    )

                    onClicked: modelData.invoke()

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
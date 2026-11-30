import QtQuick

import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland

import qs.src
import qs.src.components

AppletButton {
    id: root

    // Available power actions
    readonly property var actions: [
        {
            name: "Sleep",
            icon: "sleep",
            command: ["systemctl", "suspend"],
            confirm: false
        },
        {
            name: "Shut down",
            icon: "shutdown",
            command: ["systemctl", "poweroff"],
            confirm: true
        },
        {
            name: "Restart",
            icon: "restart",
            command: ["systemctl", "reboot"],
            confirm: true
        },
        {
            name: "Log out",
            icon: "logout",
            command: ["hyprshutdown"],
            confirm: true
        }
    ]

    property var pendingAction: null

    function execute(command) {
        powerPopup.close()
        Quickshell.execDetached(command)
    }

    // Applet configuration
iconSource: Qt.resolvedUrl("../../icons/power/shutdown.svg")
    iconSize: Theme.powerIconSize
    itemSize: Theme.powerItemSize

    active: powerPopup.visible

    onClicked: powerPopup.toggle()

    // Power popup
    AppletPopup {
        id: powerPopup

        anchorItem: root
        popupWidth: Theme.powerPopupWidth

        onVisibleChanged: {
            if (!visible)
                root.pendingAction = null
        }

        body: [
            Text {
                text: "Power"

                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeLarge
                font.bold: true
            },

            // Power actions
            Column {
                width: parent.width
                spacing: Theme.spacing

                visible: root.pendingAction === null

                Repeater {
                    model: root.actions

                    delegate: Rectangle {
                        id: actionRow

                        required property var modelData

                        width: parent.width
                        height: Theme.powerRowHeight

                        radius: Theme.radiusSmall

                        color: actionMouse.containsMouse
                            ? Theme.hover
                            : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animationFast
                            }
                        }

                        Row {
                            anchors {
                                fill: parent
                                margins: Theme.padding
                            }

                            spacing: Theme.spacing

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter

                                width: Theme.powerIconSize
                                height: width

                                source: Qt.resolvedUrl(
                                    "../../icons/power/" + actionRow.modelData.icon + ".svg"
                                )

                                mipmap: true
                            }

                            Text {
                                anchors.verticalCenter:
                                    parent.verticalCenter

                                text: actionRow.modelData.name

                                color: Theme.foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                            }
                        }

                        MouseArea {
                            id: actionMouse

                            anchors.fill: parent
                            hoverEnabled: true

                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                const action = actionRow.modelData

                                if (action.confirm)
                                    root.pendingAction = action
                                else
                                    root.execute(action.command)
                            }
                        }
                    }
                }
            },

            // Confirmation
            Column {
                width: parent.width
                spacing: Theme.spacing

                visible: root.pendingAction !== null

                Text {
                    width: parent.width

                    text: (root.pendingAction?.name ?? "")
                        + "?"

                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true

                    wrapMode: Text.WordWrap
                }

                Text {
                    width: parent.width

                    text: "Make sure your work is saved."

                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall

                    wrapMode: Text.WordWrap
                }

                Row {
                    width: parent.width
                    spacing: Theme.spacing

                    Repeater {
                        model: ["Cancel", "Confirm"]

                        delegate: Rectangle {
                            id: confirmationButton

                            required property string modelData

                            width: (parent.width
                                - parent.spacing) / 2

                            height: Theme.powerRowHeight
                            radius: Theme.radiusSmall

                            color: confirmMouse.containsMouse
                                ? Theme.hover
                                : Theme.surface

                            Text {
                                anchors.centerIn: parent

                                text: confirmationButton.modelData

                                color: text === "Confirm"
                                    ? Theme.error
                                    : Theme.foreground

                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                            }

                            MouseArea {
                                id: confirmMouse

                                anchors.fill: parent
                                hoverEnabled: true

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (confirmationButton.modelData
                                        === "Cancel") {
                                        root.pendingAction = null
                                    } else if (root.pendingAction) {
                                        root.execute(
                                            root.pendingAction.command
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        ]
    }
    GlobalShortcut {
        name: "power"
        description: "Toggle power menu"

        onPressed: powerPopup.toggle()
    }
}
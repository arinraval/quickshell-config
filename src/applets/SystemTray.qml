import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray as TrayService

import qs.src

Flow {
    id: root

    property bool horizontal: false
    property bool menuOpen: false
    readonly property int itemCount: trayRepeater.count

    spacing: Theme.traySpacing

    Repeater {
        id: trayRepeater
        model: TrayService.SystemTray.items

        delegate: Rectangle {
            id: trayItem

            required property var modelData

            width: root.horizontal
                ? Theme.trayItemSize
                : root.width
            height: Theme.trayItemSize

            radius: Theme.trayRadius
            color: mouseArea.containsMouse || trayMenu.visible
                ? Theme.trayHoverColor
                : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Theme.animationFast
                }
            }

            // Application icon
            IconImage {
                anchors.centerIn: parent

                width: Theme.trayIconSize
                height: Theme.trayIconSize

                source: trayItem.modelData.icon
                mipmap: true
            }

            // Application context menu
            QsMenuAnchor {
                id: trayMenu

                menu: trayItem.modelData.menu

                anchor.item: trayItem
                anchor.edges: Edges.Right
                anchor.gravity: Edges.Right

                onClosed: root.menuOpen = false
            }

            function openMenu() {
                root.menuOpen = true
                trayMenu.open()
            }

            // Mouse interaction
            MouseArea {
                id: mouseArea

                anchors.fill: parent

                hoverEnabled: true

                acceptedButtons: Qt.LeftButton
                    | Qt.RightButton
                    | Qt.MiddleButton

                onClicked: mouse => {
                    const item = trayItem.modelData

                    if (mouse.button === Qt.RightButton) {
                        if (item.hasMenu)
                            trayItem.openMenu()
                    } else if (mouse.button === Qt.MiddleButton) {
                        item.secondaryActivate()
                    } else if (mouse.button === Qt.LeftButton) {
                        if (item.onlyMenu && item.hasMenu)
                            trayItem.openMenu()
                        else
                            item.activate()
                    }
                }

                onWheel: wheel => {
                    const horizontal = wheel.angleDelta.x !== 0

                    trayItem.modelData.scroll(
                        horizontal
                            ? wheel.angleDelta.x
                            : wheel.angleDelta.y,
                        horizontal
                    )
                }
            }
        }
    }

    visible: trayRepeater.count > 0
}
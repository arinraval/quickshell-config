import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.src

PopupWindow {
    id: menu

    required property Item anchorItem
    required property var barWindow

    // Configuration
    property int gap: 0 // Gap between bar and popup
    property real backgroundOpacity: 1.0
    property int cornerRadius: 14
    property int animationDuration: 260
    property color highlightColor: "#33ffffff"

    // Custom icon overrides
    property var iconOverrides: ({
        "kitty": "utilities-terminal"
    })

    // Position beside the taskbar
    anchor.window: barWindow
    anchor.rect.x: barWindow.width - 1
    anchor.rect.y: anchorItem.y
    anchor.rect.width: 1
    anchor.rect.height: 1

    anchor.edges: Edges.Right | Edges.Top
    anchor.gravity: Edges.Right | Edges.Bottom
    anchor.adjustment: PopupAdjustment.SlideY
        | PopupAdjustment.ResizeX
        | PopupAdjustment.ResizeY

    implicitWidth: 420 + gap
    implicitHeight: 420

    visible: false
    grabFocus: false
    color: "transparent"
    
    HyprlandFocusGrab {
        id: focusGrab

        windows: [menu]
        active: menu.backingWindowVisible

        onCleared: menu.dismiss()

        onActiveChanged: {
            if (active)
                Qt.callLater(() => search.forceActiveFocus())
        }
    }

    // Global launcher shortcut
    GlobalShortcut {
        name: "spotlight"
        description: "Toggle Spotlight"

        onPressed: menu.toggle()
    }
    

    // Application search
    property var apps: DesktopEntries.applications.values
        .filter(app => app.name.toLowerCase()
            .includes(search.text.toLowerCase()))
        .sort((a, b) => a.name.localeCompare(b.name))

    function launch(app) {
        if (app) {
            menu.visible = false
            app.execute()
        }
    }

    onVisibleChanged: {
        if (visible) {
            search.clear()
            results.currentIndex = 0
            openingAnimation.restart()
        }
    }

    onBackingWindowVisibleChanged: {
        if (backingWindowVisible)
            Qt.callLater(() => search.forceActiveFocus())
    }

    // Menu background
    Rectangle {
        id: background

        anchors.fill: parent
        anchors.leftMargin: menu.gap

        color: Qt.rgba(
            30 / 255,
            30 / 255,
            46 / 255,
            menu.backgroundOpacity
        )

        radius: menu.cornerRadius
        border.color: "#26ffffff"
        border.width: 1

        transformOrigin: Item.TopLeft

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            // Search field
            TextField {
                id: search

                Layout.fillWidth: true
                implicitHeight: 44
                focus: true

                placeholderText: "Search applications..."
                color: "#cdd6f4"
                placeholderTextColor: "#a6adc8"
                font.pixelSize: 16

                background: Rectangle {
                    color: "#20ffffff"
                    radius: 8
                }

                onTextChanged: results.currentIndex = 0

                onAccepted: {
                    menu.launch(
                        menu.apps[Math.max(0, results.currentIndex)]
                    )
                }

                Keys.onDownPressed: results.incrementCurrentIndex()
                Keys.onUpPressed: results.decrementCurrentIndex()
            }

            // Application list
            ListView {
                id: results

                Layout.fillWidth: true
                Layout.fillHeight: true

                model: menu.apps
                clip: true
                spacing: 4
                keyNavigationWraps: true

                delegate: Rectangle {
                    id: entry

                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    height: 44
                    radius: 8

                    // Highlight only on mouse hover
                    color: mouse.containsMouse
                        ? menu.highlightColor
                        : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 12

                        IconImage {
                            implicitSize: 28

                            source: Quickshell.iconPath(
                                menu.iconOverrides[entry.modelData.id]
                                || entry.modelData.icon,
                                "application-x-executable"
                            )
                        }

                        Text {
                            anchors.verticalCenter:
                                parent.verticalCenter

                            text: entry.modelData.name
                            color: "#cdd6f4"
                            font.pixelSize: 14
                        }
                    }

                    MouseArea {
                        id: mouse

                        anchors.fill: parent
                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        onClicked: menu.launch(entry.modelData)

                        onEntered: console.log("Hover entered:", entry.modelData.name)
                        onExited: console.log("Hover exited:", entry.modelData.name)
                    }
                }
            }
        }
        Shortcut {
            sequence: "Escape"
            context: Qt.ApplicationShortcut
            enabled: menu.visible && !closingAnimation.running

            onActivated: menu.dismiss()
        }
    }

    // Opening animation
    ParallelAnimation {
        id: openingAnimation

        NumberAnimation {
            target: background
            property: "scale"

            from: 0.08
            to: 1

            duration: menu.animationDuration
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: background
            property: "opacity"

            from: 0
            to: 1

            duration: 180
            easing.type: Easing.OutQuad
        }
    }
    // Closing animation
    ParallelAnimation {
        id: closingAnimation

        NumberAnimation {
            target: background
            property: "scale"

            to: Theme.popupInitialScale

            duration: Theme.popupAnimationDuration
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: background
            property: "opacity"

            to: 0

            duration: Theme.popupFadeDuration
            easing.type: Easing.InQuad
        }

        onFinished: menu.visible = false
    }
    function dismiss() {
        if (!visible || closingAnimation.running)
            return

        openingAnimation.stop()
        closingAnimation.start()
    }

    function toggle() {
        if (visible)
            dismiss()
        else
            visible = true
    }
}
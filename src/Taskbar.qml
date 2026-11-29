import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.src
import Quickshell.Io

ListView {
    id: taskbar

    property var iconOverrides: ({
        "kitty": "utilities-terminal"
    })
    // Configuration
    property int iconSize: 28
    property int buttonMargin: 8

    property color accentColor: "#89b4fa"
    property color runningColor: "#9399b2"
    property color highlightColor: "#26ffffff"

    // Persistent pinned applications
    readonly property var pinnedApps: pinState.pinnedApps

    FileView {
        id: pinFile

        path: Quickshell.statePath("pinned-apps.json")

        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: pinState

            property var pinnedApps: [
                "firefox",
                "kitty",
                "code-oss",
                "org.kde.dolphin"
            ]
        }
    }

    // Application pinning
    function isPinned(appId) {
        return pinnedApps.some(id => resolveAppId(id) === appId)
    }

    function pin(appId) {
        if (!isPinned(appId))
            pinState.pinnedApps = [...pinnedApps, appId]
    }

    function unpin(appId) {
        pinState.pinnedApps = pinnedApps.filter(
            id => resolveAppId(id) !== appId
        )
    }

    function togglePin(appId) {
        if (isPinned(appId))
            unpin(appId)
        else
            pin(appId)
    }

    // Optional application ID overrides
    property var appAliases: ({
        // "window-class": "desktop-entry-id"
    })

    // Running windows
    readonly property var windows:
        ToplevelManager.toplevels.values

    function resolveAppId(name) {
        let id = appAliases[name] || name
        let entry = DesktopEntries.heuristicLookup(id)

        return entry ? entry.id : id
    }

    // Combine pinned and running applications
    readonly property var apps: {
        let result = []

        for (let app of pinnedApps) {
            let id = resolveAppId(app)

            if (!result.includes(id))
                result.push(id)
        }

        for (let win of windows) {
            if (!win.appId)
                continue

            let id = resolveAppId(win.appId)

            if (!result.includes(id))
                result.push(id)
        }

        return result
    }

    model: apps
    orientation: ListView.Vertical
    spacing: 4
    clip: true

    boundsBehavior: Flickable.StopAtBounds
    
    // Right-click context menu
    PopupWindow {
        id: contextMenu

        property string appId: ""

        anchor.edges: Edges.Right | Edges.Top
        anchor.gravity: Edges.Right | Edges.Bottom
        anchor.adjustment: PopupAdjustment.SlideY

        implicitWidth: 200
        implicitHeight: 76

        visible: false
        grabFocus: true
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 8

            color: "#1e1e2e"
            radius: 10

            border.color: "#26ffffff"
            border.width: 1

            Column {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                // Application name
                Text {
                    leftPadding: 8

                    text: DesktopEntries.byId(
                        contextMenu.appId
                    )?.name || contextMenu.appId

                    color: "#a6adc8"
                    font.pixelSize: 12
                }

                // Pin/unpin button
                Rectangle {
                    width: parent.width
                    height: 36
                    radius: 6

                    color: pinMouse.containsMouse
                        ? taskbar.highlightColor
                        : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8

                        text: taskbar.isPinned(contextMenu.appId)
                            ? "Unpin from taskbar"
                            : "Pin to taskbar"

                        color: "#cdd6f4"
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: pinMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            let appId = contextMenu.appId
                            contextMenu.visible = false
                            taskbar.togglePin(appId)
                        }
                    }
                }
            }
        }
    }
    delegate: Item {
        id: task

        required property string modelData

        width: ListView.view.width
        height: width

        // Application metadata
        readonly property var app:
            DesktopEntries.byId(modelData)
            || DesktopEntries.heuristicLookup(modelData)
        // All windows belonging to this application
        readonly property var clients:
            taskbar.windows.filter(
                win => taskbar.resolveAppId(win.appId)
                    === modelData
            )

        readonly property int windowCount: clients.length
        readonly property bool running: windowCount > 0

        readonly property bool focused:
            clients.some(win => win.activated)

        function launch() {
            console.log("Requested application:", modelData)

            if (app) {
                console.log("Launching:", app.id)
                console.log("Command:", JSON.stringify(app.command))
                app.execute()
            } else {
                console.warn("Desktop entry not found:", modelData)
            }
        }

        function activate() {
            if (!running) {
                launch()
                return
            }

            // Cycle if one of this app's windows is focused
            let activeIndex = clients.findIndex(
                win => win.activated
            )

            let nextIndex = (activeIndex + 1) % windowCount
            clients[nextIndex].activate()
        }

        // Circular hover background
        Rectangle {
            anchors.centerIn: parent

            width: parent.width - taskbar.buttonMargin
            height: width
            radius: width / 2

            color: mouse.containsMouse || task.focused
                ? taskbar.highlightColor
                : "transparent"
        }

        // Application icon
        IconImage {
            anchors.centerIn: parent

            implicitSize: taskbar.iconSize

            source: Quickshell.iconPath(
                task.app?.icon || task.modelData,
                "application-x-executable"
            )
        }

        // Running and focused application indicator
        Rectangle {
            anchors {
                left: parent.left
                leftMargin: 2
                verticalCenter: parent.verticalCenter
            }

            width: 3
            height: task.focused ? 22 : 14
            radius: width / 2

            visible: task.running

            color: task.focused
                ? taskbar.accentColor
                : taskbar.runningColor
        }

        // Multiple-window counter
        Rectangle {
            anchors {
                right: parent.right
                bottom: weatherApplet.top
                rightMargin: 3
                bottomMargin: 3
            }

            width: Math.max(15, countText.implicitWidth + 6)
            height: 15
            radius: height / 2

            visible: task.windowCount > 1

            color: taskbar.accentColor

            Text {
                id: countText

                anchors.centerIn: parent

                text: task.windowCount
                color: "#1e1e2e"

                font.pixelSize: 10
                font.bold: true
            }
        }

        // Mouse interaction
        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            acceptedButtons: Qt.LeftButton
                | Qt.MiddleButton
                | Qt.RightButton

            onClicked: event => {
                if (event.button === Qt.LeftButton) {
                    task.activate()
                }

                else if (event.button === Qt.MiddleButton) {
                    task.launch()
                }

                else if (event.button === Qt.RightButton) {
                    console.log("Right-clicked:", task.modelData)

                    contextMenu.visible = false
                    contextMenu.appId = task.modelData
                    contextMenu.anchor.item = task
                    contextMenu.visible = true
                }
            }
        }
    }
}
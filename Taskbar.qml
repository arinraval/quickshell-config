import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.src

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

    property var pinnedApps: [
        "firefox",
        "kitty",
        "code-oss",
        "org.kde.dolphin"
    ]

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
                bottom: parent.bottom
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

            acceptedButtons:
                Qt.LeftButton | Qt.MiddleButton

            onClicked: event => {
                if (event.button === Qt.LeftButton)
                    task.activate()

                else if (event.button === Qt.MiddleButton)
                    task.launch()
            }
        }
    }
}
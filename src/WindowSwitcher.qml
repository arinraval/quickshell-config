import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland

import qs.src

PanelWindow {
    id: root

    // Window management
    readonly property var windows:
        ToplevelManager.toplevels.values

    readonly property var activeWindow:
        ToplevelManager.activeToplevel

    property var focusHistory: []
    property var switcherWindows: []
    property var iconOverrides: ({})

    property int selectedIndex: 0

    readonly property var selectedWindow:
        switcherWindows[selectedIndex] ?? null

    // Window configuration
    visible: false
    focusable: true

    color: "transparent"

    implicitWidth: Math.min(
        Theme.switcherMaxWidth,
        screen ? screen.width - 64 : Theme.switcherMaxWidth,
        Math.max(1, switcherWindows.length)
            * Theme.switcherTileWidth
            + Math.max(0, switcherWindows.length - 1)
            * Theme.switcherSpacing
            + Theme.switcherPadding * 2
    )

    implicitHeight: Theme.switcherTileHeight
        + Theme.switcherPadding * 2
        + selectedTitle.implicitHeight
        + Theme.switcherSpacing

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-switcher"

    // Track most recently focused windows
    function remember(window) {
        if (!window)
            return

        focusHistory = [
            window,
            ...focusHistory.filter(
                win => win && win !== window
            )
        ]
    }

    onActiveWindowChanged: remember(activeWindow)

    Component.onCompleted: remember(activeWindow)

    // Remove closed windows
    onWindowsChanged: {
        focusHistory = focusHistory.filter(
            win => win && windows.includes(win)
        )

        if (!visible)
            return

        const previous = selectedWindow

        switcherWindows = switcherWindows.filter(
            win => win && windows.includes(win)
        )

        if (switcherWindows.length === 0) {
            cancel()
            return
        }

        const index = switcherWindows.indexOf(previous)

        selectedIndex = index >= 0
            ? index
            : Math.min(
                selectedIndex,
                switcherWindows.length - 1
            )
    }

    // Application metadata
    function desktopEntry(window) {
        if (!window?.appId)
            return null

        return DesktopEntries.byId(window.appId)
            || DesktopEntries.heuristicLookup(window.appId)
    }

    function applicationName(window) {
        return desktopEntry(window)?.name
            || window?.appId
            || "Application"
    }

    function applicationIcon(window) {
        const entry = desktopEntry(window)

        return Quickshell.iconPath(
            iconOverrides[entry?.id]
                || iconOverrides[window?.appId]
                || entry?.icon
                || window?.appId
                || "application-default-icon",
            "application-default-icon"
        )
    }

    // Construct a stable MRU snapshot
    function openSwitcher(direction) {
        const ordered = []

        function append(window) {
            if (window
                && windows.includes(window)
                && !ordered.includes(window)) {
                ordered.push(window)
            }
        }

        append(activeWindow)

        for (const window of focusHistory)
            append(window)

        for (const window of windows)
            append(window)

        if (ordered.length === 0)
            return

        switcherWindows = ordered

        selectedIndex = ordered.length === 1
            ? 0
            : direction > 0
                ? 1
                : ordered.length - 1

        visible = true

        ensureSelectedVisible()
    }

    // Cycle forwards or backwards
    function cycle(direction) {
        if (!visible) {
            openSwitcher(direction)
            return
        }

        const count = switcherWindows.length

        if (count === 0) {
            cancel()
            return
        }

        selectedIndex = (
            selectedIndex + direction + count
        ) % count

        ensureSelectedVisible()
    }

    function ensureSelectedVisible() {
        Qt.callLater(() => {
            if (root.visible)
                windowList.positionViewAtIndex(
                    root.selectedIndex,
                    ListView.Contain
                )
        })
    }

    // Activate selected window
    function commit() {
        if (!visible)
            return

        const window = selectedWindow

        visible = false
        switcherWindows = []
        selectedIndex = 0

        if (window && windows.includes(window))
            window.activate()
    }

    // Close without switching windows
    function cancel() {
        visible = false
        switcherWindows = []
        selectedIndex = 0
    }
    // Keep input focus within the switcher
    HyprlandFocusGrab {
        windows: [root]
        active: root.backingWindowVisible

        onCleared: root.cancel()
    }
    // Native Hyprland shortcuts
    GlobalShortcut {
        name: "switcherNext"
        description: "Select next window"

        onPressed: root.cycle(1)
    }

    GlobalShortcut {
        name: "switcherPrevious"
        description: "Select previous window"

        onPressed: root.cycle(-1)
    }

    GlobalShortcut {
        name: "switcherCancel"
        description: "Cancel window switching"

        onPressed: root.cancel()
    }

    // IPC interface
    IpcHandler {
        target: "switcher"

        function next(): void {
            root.cycle(1)
        }

        function previous(): void {
            root.cycle(-1)
        }

        function commit(): void {
            root.commit()
        }

        function cancel(): void {
            root.cancel()
        }
    }

    // Switcher appearance
    Rectangle {
        anchors.fill: parent

        radius: Theme.radiusLarge
        color: Theme.switcherBackground

        border.color: Theme.borderColor
        border.width: Theme.borderWidth

        antialiasing: true

        Column {
            anchors.fill: parent
            anchors.margins: Theme.switcherPadding

            spacing: Theme.switcherSpacing

            // Available windows
            ListView {
                id: windowList

                width: parent.width
                height: Theme.switcherTileHeight

                orientation: ListView.Horizontal

                spacing: Theme.switcherSpacing

                clip: true
                interactive: false

                boundsBehavior: Flickable.StopAtBounds

                model: root.switcherWindows

                currentIndex: root.selectedIndex

                delegate: Rectangle {
                    id: windowTile

                    required property var modelData
                    required property int index

                    readonly property bool selected:
                        index === root.selectedIndex

                    width: Theme.switcherTileWidth
                    height: Theme.switcherTileHeight

                    radius: Theme.radiusLarge

                    color: selected
                        ? Theme.switcherSelectedColor
                        : tileMouse.containsMouse
                            ? Theme.hover
                            : "transparent"

                    border.width: selected ? 2 : 0
                    border.color: Theme.switcherSelectedBorder

                    antialiasing: true

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animationFast
                        }
                    }

                    Column {
                        anchors.centerIn: parent

                        width: parent.width - 16

                        spacing: 6

                        // Application icon
                        IconImage {
                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            width: Theme.switcherIconSize
                            height: width

                            source: root.applicationIcon(
                                windowTile.modelData
                            )

                            mipmap: true
                        }

                        // Application name
                        Text {
                            width: parent.width

                            text: root.applicationName(
                                windowTile.modelData
                            )

                            textFormat: Text.PlainText

                            horizontalAlignment: Text.AlignHCenter

                            color: Theme.foreground

                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: windowTile.selected

                            elide: Text.ElideRight
                        }

                        // Window title
                        Text {
                            width: parent.width

                            text: windowTile.modelData?.title
                                || ""

                            textFormat: Text.PlainText

                            horizontalAlignment: Text.AlignHCenter

                            color: Theme.muted

                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall

                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: tileMouse

                        anchors.fill: parent

                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.selectedIndex = windowTile.index
                            root.commit()
                        }
                    }
                }
            }

            // Selected window title
            Text {
                id: selectedTitle

                width: parent.width

                text: root.selectedWindow?.title || ""

                textFormat: Text.PlainText

                horizontalAlignment: Text.AlignHCenter

                color: Theme.foreground

                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                elide: Text.ElideRight
            }
        }
    }
}
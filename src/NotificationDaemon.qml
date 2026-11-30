import QtQuick

import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

import qs.src
import qs.src.components

Scope {
    id: root

    property var screen: null

    property bool doNotDisturb: false
    property bool centreOpen: false

    property var unreadIds: []
    property Notification toast: null

    // Notification history, newest first
    readonly property var history:
        server.trackedNotifications.values
            .filter(notification => !notification.transient)
            .reverse()

    readonly property int unreadCount:
        history.filter(
            notification => unreadIds.includes(notification.id)
        ).length

    // Mark all notifications as read
    function markAllRead() {
        unreadIds = []
    }

    // Clear notification history
    function clearAll() {
        const notifications = history.slice()

        for (const notification of notifications)
            notification.dismiss()

        unreadIds = []
    }

    // Remove the temporary popup without deleting history
    function hideToast() {
        toastTimer.stop()

        const previous = toast
        toast = null

        // Transient notifications must not remain in history.
        if (previous?.transient && previous.tracked)
            previous.expire()
    }

    // Show temporary popup
    function showToast(notification) {
        hideToast()

        toast = notification

        toastTimer.interval = notification.expireTimeout > 0
            ? Math.max(
                1000,
                Math.min(30000, notification.expireTimeout * 1000)
            )
            : Theme.notificationToastDuration

        toastTimer.restart()
    }

    // Opening the centre marks notifications as read
    onCentreOpenChanged: {
        if (centreOpen) {
            markAllRead()
            hideToast()
        }
    }

    onDoNotDisturbChanged: {
        if (doNotDisturb)
            hideToast()
    }

    // Native desktop notification server
    NotificationServer {
        id: server

        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true

        persistenceSupported: true
        keepOnReload: true

        onNotification: notification => {
            const showPopup = !root.doNotDisturb
                && !root.centreOpen
                && !notification.lastGeneration

            // Do not retain suppressed transient notifications.
            if (notification.transient && !showPopup)
                return

            notification.tracked = true

            const notificationId = notification.id

            // Clean up when the notification is closed.
            notification.closed.connect(() => {
                root.unreadIds = root.unreadIds.filter(
                    id => id !== notificationId
                )

                if (root.toast === notification) {
                    toastTimer.stop()
                    root.toast = null
                }
            })

            // Register unread notification.
            if (!notification.transient
                && !notification.lastGeneration
                && !root.centreOpen
                && !root.unreadIds.includes(notificationId)) {

                root.unreadIds = [
                    ...root.unreadIds,
                    notificationId
                ]
            }

            if (showPopup)
                root.showToast(notification)
        }
    }

    // Automatically hide temporary notifications
    Timer {
        id: toastTimer

        interval: Theme.notificationToastDuration
        repeat: false

        onTriggered: root.hideToast()
    }

    // Temporary desktop notification
    PanelWindow {
        id: toastWindow

        screen: root.screen

        anchors {
            top: true
            right: true
        }

        margins {
            top: Theme.notificationToastMargin
            right: Theme.notificationToastMargin
        }

        implicitWidth: Theme.notificationToastWidth
        implicitHeight: toastCard.implicitHeight

        visible: root.toast !== null
            && !root.doNotDisturb
            && !root.centreOpen

        color: "transparent"

        focusable: false
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-notifications"

        NotificationCard {
            id: toastCard

            width: parent.width

            notification: root.toast
            compact: true
        }
    }
}
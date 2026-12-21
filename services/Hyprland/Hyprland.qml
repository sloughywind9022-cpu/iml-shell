
import QtQuick
import Quickshell
import "EventSync.js" as Sync
import Quickshell.Hyprland as QsHyprland

QtObject {
    id: service

    // Connection status
    readonly property bool available:
        QsHyprland.Hyprland.focusedMonitor !== null

    // Workspace data
    readonly property var workspaces:
        QsHyprland.Hyprland.workspaces

    readonly property var focusedWorkspace:
        QsHyprland.Hyprland.focusedWorkspace

    // Window data
    readonly property var activeWindow:
        QsHyprland.Hyprland.activeToplevel

    // Monitor data
    readonly property var monitors:
        QsHyprland.Hyprland.monitors

    readonly property var focusedMonitor:
        QsHyprland.Hyprland.focusedMonitor

    // One recovery coordinator; no extra socket, polling process or shadow model.
    readonly property bool canRequest:
        !!QsHyprland.Hyprland.requestSocketPath
    property int pendingMask: 0
    property int lastSubmittedMask: 0
    property int batches: 0
    property double lastBatchAt: 0
    property string lastError: ""

    property Timer syncTimer: Timer {
        interval: 250
        repeat: false
        onTriggered: service.flush()
    }
    property Connections compositorEvents: Connections {
        target: QsHyprland.Hyprland
        function onRawEvent(event) {
            // Use only the event name; never store or parse window titles/payloads.
            const mask = Sync.eventMask(event?.name)
            if (mask) service.requestSync(mask)
        }
    }
    property Connections screenEvents: Connections {
        target: Quickshell
        function onScreensChanged() { service.requestSync(Sync.ALL) }
    }

    // Startup and socket path changes are one-shot requests.
    Component.onCompleted: requestSync(Sync.ALL)
    onCanRequestChanged: {
        if (!canRequest) {
            pendingMask = 0
            syncTimer?.stop()
        } else {
            Qt.callLater(() => service.requestSync(Sync.ALL))
        }
    }

    function requestSync(mask) {
        if (!canRequest || !Sync.validMask(mask)) return false
        pendingMask = Sync.merge(pendingMask, mask)
        // Do not restart: continuous bursts must not starve the pending batch.
        if (!syncTimer.running) syncTimer.start()
        return true
    }
    function flush() {
        const mask = pendingMask
        pendingMask = 0
        if (!canRequest || !Sync.validMask(mask)) return
        lastSubmittedMask = 0
        lastError = ""
        batches += 1
        lastBatchAt = Date.now()
        try {
            const result = Sync.execute(mask, QsHyprland.Hyprland)
            lastSubmittedMask = result.submittedMask
            lastError = result.errors.join(", ")
        } catch (error) {
            // A failed refresh request does not stop normal live QS updates.
            lastError = String(error)
        }
        if (pendingMask && !syncTimer.running) syncTimer.start()
    }
    function refreshWorkspaces() { return requestSync(Sync.WORKSPACES) }
    function refreshMonitors() { return requestSync(Sync.MONITORS) }
    function refreshWindows() { return requestSync(Sync.WINDOWS) }
    function resync() { return requestSync(Sync.ALL) }
    function syncStatus() {
        return JSON.stringify({
            available: available, canRequest: canRequest,
            pendingMask: pendingMask, lastSubmittedMask: lastSubmittedMask,
            batches: batches, lastBatchAt: lastBatchAt, lastError: lastError
        })
    }

    function dispatch(request) {
        QsHyprland.Hyprland.dispatch(request)
    }
}

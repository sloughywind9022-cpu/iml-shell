// services/Notifications/Notifications.qml

import QtQuick
import Quickshell
import Quickshell.Io
import "../System/Availability.js" as Cap
import Quickshell.Services.Notifications

QtObject {
    id: service
    
    // Read-only ownership check. Never replace or terminate another daemon.
    property string ownerState: "unknown"
    readonly property bool available: ownerState === "iml"

    property Process ownerProbe: Process {
        command: ["sh", "-c", "command -v busctl >/dev/null 2>&1 && busctl --user --timeout=2s call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus GetConnectionUnixProcessID s org.freedesktop.Notifications 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: service.ownerState = Cap.notificationOwner(text, Quickshell.processId)
        }
    }
    property Timer ownerPoll: Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: if (!service.ownerProbe.running) service.ownerProbe.running = true
    }
    Component.onCompleted: ownerProbe.running = true

    // ==================== HISTORY ====================
    
    property int maxHistory: 50
    property var history: []
    property string selectedApp: "All"
    
    // ==================== NOTIFICATION STATE ====================
    
    property bool dnd: false
    
    readonly property int historyCount: history.length
    
    // ==================== FILTER ====================
    
    readonly property var availableApps: {
        const apps = ["All"]
        
        for (const item of history) {
            const name = item.appName || "System"
            
            if (!apps.includes(name))
            apps.push(name)
        }
        
        return apps
    }
    
    readonly property var filteredHistory: {
        if (selectedApp === "All")
        return history
        
        return history.filter(
        item => (item.appName || "System") === selectedApp
        )
    }
    
    // ==================== NOTIFICATION SERVER ====================
    
    property NotificationServer server: NotificationServer {
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        
        onNotification: notification => {
            notification.tracked = true
            
            const entry = {
                id: notification.id + "_" + Date.now(),
                appName: notification.appName || "System",
                appIcon: notification.appIcon || "",
                summary: notification.summary || "",
                body: notification.body || "",
                urgency: notification.urgency ?? 1,
                timestamp: Qt.formatDateTime(
                new Date(),
                "HH:mm"
                )
            }
            
            let updated = [entry, ...service.history]
            
            if (updated.length > service.maxHistory)
            updated = updated.slice(0, service.maxHistory)
            
            service.history = updated
            
            console.info(
            "[Notifications] Logged:",
            entry.appName,
            "|",
            entry.summary
            )
        }
    }
    
    // ==================== ACTIVE MODEL ====================
    
    readonly property var model: server.trackedNotifications
    
    // ==================== ACTIONS ====================
    
    function toggleDnd() {
        dnd = !dnd
    }
    
    function removeHistoryItem(id) {
        const updated = history.filter(item => item.id !== id)
        
        history = updated
        
        if (
        selectedApp !== "All" &&
        !updated.some(
        item => (item.appName || "System") === selectedApp
        )
        ) {
            selectedApp = "All"
        }
    }
    
    function clearHistory() {
        history = []
        selectedApp = "All"
    }
}

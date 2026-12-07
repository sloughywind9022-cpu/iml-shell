
import QtQuick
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

    function refreshWorkspaces() {
        QsHyprland.Hyprland.refreshWorkspaces()
    }

    function refreshMonitors() {
        QsHyprland.Hyprland.refreshMonitors()
    }

    function refreshWindows() {
        QsHyprland.Hyprland.refreshToplevels()
    }

    function dispatch(request) {
        QsHyprland.Hyprland.dispatch(request)
    }
}

import QtQuick
import Quickshell.Hyprland as QsHyprland
import "OutputProjection.js" as Output

QtObject {
    id: service
    property var syncService: null
    readonly property var focusedWorkspace: QsHyprland.Hyprland.focusedWorkspace
    readonly property var workspaceToplevels: focusedWorkspace?.toplevels?.values ?? []
    readonly property var active: QsHyprland.Hyprland.activeToplevel
    readonly property var all: QsHyprland.Hyprland.toplevels
    readonly property var mapping: Output.activeMapping(
        QsHyprland.Hyprland.workspaces?.values ?? [],
        active, QsHyprland.Hyprland.focusedMonitor?.name ?? "",
        Output.names(QsHyprland.Hyprland.monitors?.values ?? []))
    readonly property var focusedToplevel: mapping?.toplevel ?? null
    readonly property string title: mapping?.title ?? ""
    readonly property string address: mapping?.address ?? ""
    readonly property string appId: mapping?.appId ?? ""
    readonly property bool isUrgent: mapping?.urgent ?? false
    readonly property var activeWorkspace: mapping?.workspaceId ?? null
    function titleFor(name) { return name && mapping?.monitorName === name ? title : "" }
    function refresh() { return syncService?.refreshWindows() ?? false }
}

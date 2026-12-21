import QtQuick
import Quickshell.Hyprland as QsHyprland
import "WorkspaceProjection.js" as Projection

QtObject {
    id: service

    // Compatibility: keep the live ObjectModel available to existing callers.
    readonly property var all: QsHyprland.Hyprland.workspaces
    readonly property var focused: QsHyprland.Hyprland.focusedWorkspace
    readonly property var focusedMonitor: QsHyprland.Hyprland.focusedMonitor
    readonly property var focusedId: Projection.validId(focused?.id) ? focused.id : null
    readonly property string focusedName: focused?.name ?? ""
    readonly property var projected: Projection.project(all?.values ?? [], focused, focusedMonitor)

    property var orderedIds: []
    function syncIds() {
        const next = Projection.orderedIds(projected ?? [], orderedIds)
        if (next !== orderedIds) orderedIds = next
    }
    onProjectedChanged: syncIds()
    Component.onCompleted: syncIds()

    function record(id) {
        return projected.find(r => r.id === id) ?? null
    }
    function activate(id) {
        return Projection.activateExisting(all?.values ?? [], id, focusedMonitor)
    }
    function cycle(delta) {
        // Use the monitor's active desktop, even while a special overlay exists.
        const currentId = focusedMonitor?.activeWorkspace?.id ?? focusedId
        const id = Projection.nextId(projected, focusedMonitor?.name ?? "", currentId, delta)
        return id !== null && activate(id)
    }
    function refresh() {
        QsHyprland.Hyprland.refreshWorkspaces()
    }
}

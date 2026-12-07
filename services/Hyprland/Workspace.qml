
import QtQuick
import Quickshell.Hyprland as QsHyprland

QtObject {
    id: service

    readonly property var all:
        QsHyprland.Hyprland.workspaces

    readonly property var focused:
        QsHyprland.Hyprland.focusedWorkspace

    readonly property int focusedId:
        focused?.id ?? -1

    readonly property string focusedName:
        focused?.name ?? ""

    function activate(id) {
        const list = all?.values ?? []

        for (const workspace of list) {
            if (workspace.id === id) {
                workspace.activate()
                return true
            }
        }

        return false
    }

    function refresh() {
        QsHyprland.Hyprland.refreshWorkspaces()
    }
}

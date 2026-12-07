
import QtQuick
import Quickshell.Hyprland as QsHyprland

QtObject {
    id: service
    
    // Workspace đang được focus
    readonly property var focusedWorkspace:
    QsHyprland.Hyprland.focusedWorkspace
    
    // Danh sách cửa sổ thuộc workspace hiện tại
    readonly property var workspaceToplevels:
    focusedWorkspace?.toplevels?.values ?? []
    
    // Cửa sổ active trong workspace hiện tại
    readonly property var focusedToplevel:
    workspaceToplevels.find(window => window.activated) ?? null
    
    // Giữ lại active toàn cục để sử dụng khi cần
    readonly property var active:
    QsHyprland.Hyprland.activeToplevel
    
    readonly property var all:
    QsHyprland.Hyprland.toplevels
    
    // Thông tin cửa sổ thuộc workspace đang focus
    readonly property string title:
    focusedToplevel?.title ?? ""
    
    readonly property string address:
    focusedToplevel?.address ?? ""
    
    readonly property string appId:
    focusedToplevel?.wayland?.appId ?? ""
    
    readonly property bool isUrgent:
    focusedToplevel?.urgent ?? false
    
    readonly property var activeWorkspace:
    focusedToplevel?.workspace?.id ?? -1
    
    function refresh() {
        QsHyprland.Hyprland.refreshToplevels()
    }
}

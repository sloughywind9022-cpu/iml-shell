// services/Notifications/NotificationCenter.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../config"

PanelWindow {
    id: root
    
    property var runtime: null
    property bool outputAvailable: true
    property bool historyOpened: false
    
    readonly property var notifService: runtime?.notifications ?? null
    readonly property bool dnd: notifService?.dnd ?? false
    readonly property var activeToasts: notifService?.model?.values ?? []
    readonly property var historyList: notifService?.filteredHistory ?? []
    readonly property var appFilters: notifService?.availableApps ?? ["All"]
    
    anchors {
        top: true
        right: true
        bottom: true
    }
    margins {
        top: 68
        right: 16
        bottom: 16
    }
    
    implicitWidth: 380
    color: "transparent"
    visible: root.outputAvailable && (root.historyOpened || (!root.dnd && root.activeToasts.length > 0))
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "iml-notifications"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: historyOpened ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    
    // Khớp trực tiếp với `iml-ctl notifications [open|close|toggle]`
    IpcHandler {
        target: "notifications"
        
        function open() { root.historyOpened = true }
        function close() { root.historyOpened = false }
        function toggle() { root.historyOpened = !root.historyOpened }
    }
    
    // Chỉ bắt chuột ở khu vực đang hiển thị
    mask: Region {
        item: root.historyOpened ? historyDrawer : toastCol
    }
    
    // =========================================================
    // CHẾ ĐỘ 1: TOAST THÔNG BÁO MỚI (Ẩn khi đang mở History)
    // =========================================================
    Column {
        id: toastCol
        width: parent.width
        spacing: 10
        visible: !root.historyOpened && !root.dnd && root.activeToasts.length > 0
        
        Repeater {
            model: root.activeToasts
            
            delegate: Rectangle {
                id: toast
                required property var modelData
                
                width: toastCol.width
                height: toastContent.implicitHeight + 24
                radius: 14
                color: Theme.surface
                border.width: 1
                border.color: modelData.urgency === 2 ? Theme.coral : Theme.borderSubtle
                
                Timer {
                    interval: 5000
                    running: toast.modelData.urgency !== 2 && !toastHover.hovered
                    onTriggered: toast.modelData.dismiss()
                }
                
                HoverHandler { id: toastHover }
                
                ColumnLayout {
                    id: toastContent
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 12
                    }
                    spacing: 4
                    
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: toast.modelData.appName || "Notification"
                            color: Theme.coral
                            font.pixelSize: 11
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        ImLIcon {
                            name: "close"
                            color: Theme.muted
                            size: 18
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: toast.modelData.dismiss()
                            }
                        }
                    }
                    
                    Text {
                        Layout.fillWidth: true
                        text: toast.modelData.summary || ""
                        color: Theme.foreground
                        font.pixelSize: 13
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    
                    Text {
                        Layout.fillWidth: true
                        visible: (toast.modelData.body ?? "") !== ""
                        text: toast.modelData.body || ""
                        color: Theme.muted
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
    
    // =========================================================
    // CHẾ ĐỘ 2: PANEL LỊCH SỬ & BỘ LỌC THEO APP
    // =========================================================
    Rectangle {
        id: historyDrawer
        visible: root.historyOpened
        width: parent.width
        height: Math.min(parent.height, 640)
        radius: 16
        color: Theme.surfaceElevated
        border.width: 1
        border.color: Theme.borderSubtle
        
        focus: root.historyOpened
        Keys.onEscapePressed: root.historyOpened = false
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12
            
            // Header: Tiêu đề + DND + Clear All + Close
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                
                ImLIconLabel {
                    iconSize: 22
                    iconName: "bell"
                    text: "Notifications"
                    color: Theme.foreground
                    font.pixelSize: 16
                    font.bold: true
                }
                
                Rectangle {
                    height: 20
                    implicitWidth: countText.implicitWidth + 12
                    radius: 10
                    color: Theme.coralSubtle
                    Text {
                        id: countText
                        anchors.centerIn: parent
                        text: root.historyList.length
                        color: Theme.coral
                        font.pixelSize: 11
                        font.bold: true
                    }
                }
                
                Item { Layout.fillWidth: true }
                
                // Nút bật/tắt Do Not Disturb
                Rectangle {
                    width: 28; height: 28; radius: 8
                    color: root.dnd ? Theme.coralSubtle : Theme.surfaceAlt
                    border.width: 1
                    border.color: root.dnd ? Theme.coral : Theme.borderSubtle
                    
                    ImLIcon {
                        anchors.centerIn: parent
                        name: root.dnd ? "do-not-disturb" : "bell"
                        color: root.dnd ? Theme.coral : Theme.foregroundMuted
                        size: 20
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.notifService?.toggleDnd()
                    }
                }
                
                // Nút Clear All
                Rectangle {
                    height: 28
                    implicitWidth: clearLabel.implicitWidth + 16
                    radius: 8
                    visible: (root.notifService?.history?.length ?? 0) > 0
                    color: clearMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceAlt
                    
                    Text {
                        id: clearLabel
                        anchors.centerIn: parent
                        text: "Clear all"
                        color: Theme.coralLight
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.notifService?.clearHistory()
                    }
                }
                
                // Nút đóng
                Rectangle {
                    width: 28; height: 28; radius: 14
                    color: closeHistMouse.containsMouse ? Theme.surfaceAlt : "transparent"
                    ImLIcon {
                        anchors.centerIn: parent
                        name: "close"
                        color: Theme.muted
                        size: 18
                    }
                    MouseArea {
                        id: closeHistMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.historyOpened = false
                    }
                }
            }
            
            // Thanh Filter Chips theo từng App (Cuộn ngang)
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                contentWidth: filterRow.implicitWidth
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                
                Row {
                    id: filterRow
                    spacing: 6
                    
                    Repeater {
                        model: root.appFilters
                        
                        delegate: Rectangle {
                            required property string modelData
                            readonly property bool isSelected:
                            (root.notifService?.selectedApp ?? "All") === modelData
                            
                            height: 28
                            implicitWidth: chipText.implicitWidth + 20
                            radius: 14
                            color: isSelected ? Theme.coral : (chipMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceAlt)
                            border.width: 1
                            border.color: isSelected ? Theme.coral : Theme.borderSubtle
                            
                            Behavior on color { ColorAnimation { duration: 140 } }
                            
                            Text {
                                id: chipText
                                anchors.centerIn: parent
                                text: modelData
                                color: isSelected ? Theme.textOnAccent : Theme.foregroundMuted
                                font.pixelSize: 11
                                font.bold: isSelected
                            }
                            
                            MouseArea {
                                id: chipMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.notifService)
                                    root.notifService.selectedApp = modelData
                                }
                            }
                        }
                    }
                }
            }
            
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }
            
            // Danh sách thông báo đã lọc
            ListView {
                id: historyView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                boundsBehavior: Flickable.StopAtBounds
                model: root.historyList
                
                // Empty State
                Text {
                    anchors.centerIn: parent
                    visible: historyView.count === 0
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.notifService?.ownerState === "external" ? "Another notification service is active"
                        : root.notifService?.ownerState === "iml" ? "No notifications"
                        : "Notification ownership unknown"
                    color: Theme.subtle
                    font.pixelSize: 13
                }
                
                delegate: Rectangle {
                    id: histItem
                    required property var modelData
                    
                    width: historyView.width
                    height: histCol.implicitHeight + 20
                    radius: 12
                    color: itemHover.hovered ? Theme.surfaceAlt : Theme.surface
                    border.width: 1
                    border.color: modelData.urgency === 2 ? Theme.coral : Theme.borderSubtle
                    
                    HoverHandler { id: itemHover }
                    
                    ColumnLayout {
                        id: histCol
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 10
                        }
                        spacing: 4
                        
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            
                            Text {
                                text: histItem.modelData.appName
                                color: Theme.coral
                                font.pixelSize: 11
                                font.bold: true
                            }
                            
                            Text {
                                text: "· " + histItem.modelData.timestamp
                                color: Theme.subtle
                                font.pixelSize: 10
                            }
                            
                            Item { Layout.fillWidth: true }
                            
                            ImLIcon {
                                name: "close"
                                color: Theme.muted
                                size: 18
                                opacity: itemHover.hovered ? 1.0 : 0.4
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.notifService?.removeHistoryItem(histItem.modelData.id)
                                }
                            }
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: histItem.modelData.summary
                            color: Theme.foreground
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            visible: histItem.modelData.body !== ""
                            text: histItem.modelData.body
                            color: Theme.muted
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}

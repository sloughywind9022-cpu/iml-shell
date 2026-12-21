// surfaces/Dashboard/Dashboard.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Launcher"
import "../../config"

PanelWindow {
    id: root
    
    property var runtime
    property bool outputAvailable: true
    property bool opened: false
    property bool fadingOut: false
    
    visible: outputAvailable && (opened || fadingOut)
    color: "transparent"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "iml-dashboard"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    
    IpcHandler {
        target: "dashboard"
        
        function toggle() {
            if (root.opened)
            root.closeDashboard()
            else
            root.openDashboard()
        }
        
        function open() { root.openDashboard() }
        function close() { root.closeDashboard() }
    }
    
    function openDashboard() {
        fadingOut = false
        opened = true
        launcher.forceFocus()
    }
    
    function closeDashboard() {
        fadingOut = true
        opened = false
        hideTimer.restart()
    }
    
    Timer {
        id: hideTimer
        interval: 150
        onTriggered: root.fadingOut = false
    }
    
    // Backdrop làm tối nền phía sau
    Rectangle {
        anchors.fill: parent
        color: Theme.backdrop
        opacity: root.opened ? 0.72 : 0
        
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        
        MouseArea {
            anchors.fill: parent
            onClicked: root.closeDashboard()
        }
    }
    
    // Card Dashboard căn giữa cân đối, chừa TopBar phía trên
    Rectangle {
        id: dashboardCard
        
        width: Math.min(1260, parent.width - 96)
        height: Math.min(780, parent.height - 116)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 18
        
        radius: 20
        color: "#eb1a1d24"
        border.width: 1
        border.color: "#28ffffff"
        
        opacity: root.opened ? 1.0 : 0.0
        scale: root.opened ? 1.0 : 0.97
        
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuint }
        }
        
        focus: root.opened
        Keys.onEscapePressed: root.closeDashboard()
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 16
            
            // Header Top
            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    text: "Dashboard"
                    color: Theme.coral
                    font.pixelSize: 20
                    font.bold: true
                }
                
                Item { Layout.fillWidth: true }
                
                Rectangle {
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    radius: 15
                    color: closeMouse.containsMouse ? Theme.surfaceAlt : "transparent"
                    Text {
                        text: "✕"
                        color: Theme.foregroundMuted
                        font.pixelSize: 13
                        anchors.centerIn: parent
                    }
                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.closeDashboard()
                    }
                }
            }
            
            // Nội dung chính: Trái (ResourcePanel 315px) + Phải (Launcher)
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 22
                
                ResourcePanel {
                    runtime: root.runtime
                    Layout.preferredWidth: 400
                    Layout.fillHeight: true
                }
                
                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    color: "#26ffffff"
                }
                
                Launcher {
                    id: launcher
                    runtime: root.runtime
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    onAppLaunched: root.closeDashboard()
                    onEscaped: root.closeDashboard()
                }
            }
            
            // Dải thông tin đáy: Network (trái) & System Overview (phải)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10
                
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#26ffffff"
                }
                
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 20
                    
                    NetworkPanel {
                        runtime: root.runtime
                        Layout.fillWidth: true
                    }
                    
                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 14
                        color: Theme.borderSubtle
                    }
                    
                    Overview {
                        runtime: root.runtime
                    }
                }
            }
        }
    }
}

import "../ControlCenter"
import "../Notifications"
import QtQuick
import Quickshell
import "../../config"

Item {
    id: root
    
    property var runtime
    property var panelWindow
    property bool centerHovered: false
    
    
    anchors.fill: parent
    
    // Left Island
    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            leftMargin: 16
            topMargin: 10
        }
        
        width: leftSection.implicitWidth + 20
        height: 48
        radius: 16
        color: Theme.surfaceElevated
        
        LeftSection {
            id: leftSection
            anchors.centerIn: parent
            runtime: root.runtime
        }
    }
    
    // Center Island
    Rectangle {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
            topMargin: 10
        }
        
        width: centerSection.implicitWidth + 24
        height: 48
        radius: 16
        color: Theme.surfaceElevated
        
        CenterSection {
            id: centerSection
            anchors.centerIn: parent
        }
        HoverHandler {
            id: centerHoverHandler
            
            onHoveredChanged: {
                
                if (centerHoverHandler.hovered) {
                    centerCloseTimer.stop()
                    root.centerHovered = true
                } else {
                    centerCloseTimer.restart()
                }
            }
        }
        
    }
    
    // Right Island
    Rectangle {
        id: rightIsland
        
        anchors {
            right: parent.right
            top: parent.top
            rightMargin: 16
            topMargin: 10
        }
        
        width: rightContent.implicitWidth + 20
        height: 48
        radius: 16
        color: Theme.surfaceElevated
        
        Row {
            id: rightContent
            
            anchors.centerIn: parent
            spacing: 12
            
            RightSection {
                id: rightSection
                
                network: root.runtime.network
                audio: root.runtime.audio
                battery: root.runtime.battery
                
            }
            
            
            Tray {
                panelWindow: root.panelWindow
            }
        }
        
        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    closeTimer.stop()
                    controlCenter.opened = true
                } else {
                    closeTimer.start()
                }
            }
            
        }
        
    }
    
    // Notification Bell Pill (đặt ngay cạnh Left Island hoặc bên trái Right Island)
    Rectangle {
        anchors {
            right: rightIsland.left
            top: parent.top
            rightMargin: 8
            topMargin: 10
        }
        
        width: bellRow.implicitWidth + 20
        height: 48
        radius: 16
        color: bellHover.hovered ? Theme.surfaceAlt : Theme.surfaceElevated
        
        HoverHandler { id: bellHover }
        
        Row {
            id: bellRow
            anchors.centerIn: parent
            spacing: 6
            
            Text {
                text: (root.runtime?.notifications?.historyCount ?? 0) > 0
                ? "󱅫"
                : "󰂚"
                
                color: Theme.coral
                font.pixelSize: 16
            }
            
            Text {
                visible: (root.runtime?.notifications?.historyCount ?? 0) > 0
                text: root.runtime?.notifications?.historyCount ?? 0
                
                color: Theme.foreground
                font.pixelSize: 12
                font.bold: true
            }
        }
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([
                "sh", "-c",
                "qs -p \"$HOME/.config/iml-shell\" ipc call notifications toggle"
            ])
        }
    }
    
    
    Timer {
        id: closeTimer
        
        interval: 250
        onTriggered: controlCenter.opened = false
    }
    Timer {
        id: centerCloseTimer
        interval: 250
        repeat: false
        
        onTriggered: {
            root.centerHovered = false
        }
    }
    
    ControlCenter {
        id: controlCenter
        
        runtime: root.runtime
        anchorWindow: root.panelWindow
        hoverHandler: function(hovered) {
            if (hovered)
            closeTimer.stop();
            else
            closeTimer.start();
        }
    }
    
}

import QtQuick
import "../../config/InteractionPolicy.js" as InteractionPolicy
import QtQuick.Controls
import Quickshell
import "../../config"

Item {
    id: root
    
    property var runtime
    property var panelWindow
    property string monitorName: ""
    property bool centerHovered: false
    property var controlPopup: null
    property bool controlPinned: false
    signal notificationToggleRequested()
    signal dashboardToggleRequested()

    function handleControlHover(hovered) {
        if (hovered) closeTimer.stop()
        else closeTimer.start()
    }
    
    
    anchors.fill: parent
    
    // Left Island
    Rectangle {
        id: leftIsland
        anchors {
            left: parent.left
            top: parent.top
            leftMargin: 16
            topMargin: 10
        }
        
        width: Math.min(leftSection.implicitWidth + 20, Math.max(0, Math.min(centerIsland.x, bellIsland.x) - 24))
        height: 48
        radius: 16
        color: Theme.surfaceElevated
        
        Flickable {
            id: leftScroll
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            contentWidth: leftSection.implicitWidth
            contentHeight: height
            clip: true
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentWidth > width
            ScrollBar.horizontal: ScrollBar {
                policy: leftScroll.contentWidth > leftScroll.width ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
            }
            LeftSection {
                id: leftSection
                width: implicitWidth
                height: leftScroll.height
                onDashboardToggleRequested: root.dashboardToggleRequested()
                monitorName: root.monitorName
                runtime: root.runtime
            }
        }
    }
    
    // Center Island
    Rectangle {
        id: centerIsland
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
            id: rightHover
            onHoveredChanged: {
                if (hovered) {
                    closeTimer.stop()
                    if (root.controlPopup) root.controlPopup.opened = true
                } else {
                    closeTimer.start()
                }
            }
            
        }
        
    }
    
    // Notification Bell Pill (đặt ngay cạnh Left Island hoặc bên trái Right Island)
    Rectangle {
        id: bellIsland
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
            
            ImLIcon {
                name: "bell"
                color: Theme.coral
                size: 20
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
            onClicked: root.notificationToggleRequested()
        }
    }
    
    
    Timer {
        id: closeTimer
        
        interval: root.runtime?.settings?.hoverCloseDelayMs ?? 250
        onTriggered: {
            if (root.controlPopup && InteractionPolicy.shouldClose(root.controlPinned, rightHover.hovered, root.controlPopup.anyHovered))
                root.controlPopup.opened = false
        }
    }
    Timer {
        id: centerCloseTimer
        interval: root.runtime?.settings?.hoverCloseDelayMs ?? 250
        repeat: false
        
        onTriggered: {
            root.centerHovered = false
        }
    }
    

}


import QtQuick
import Quickshell
import Quickshell.Wayland
import QtQuick.Layouts
import "../../config"

PanelWindow {
    id: root
    
    property bool opened: false
    property bool hovered: false
    property var mediaService: null
    
    signal hoverChanged(bool hovered)
    
    implicitHeight: 246
    
    anchors {
        top: true
        left: true
        right: true
    }
    
    visible: opened
    color: "transparent"
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "iml-media-center"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    
    // Only the actual popup card receives pointer input.
    // Everything outside it passes through to the windows below.
    mask: Region {
        item: popupCard
    }
    
    Rectangle {
        id: popupCard
        
        width: 480
        height: 190
        radius: 24
        color: Theme.surfaceElevated
        
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
            topMargin: 56
        }
        
        HoverHandler {
            onHoveredChanged: {
                root.hovered = hovered
                root.hoverChanged(hovered)
            }
        }
        
        
        
        Row {
            anchors.centerIn: parent
            width: popupCard.width - 48
            spacing: 18
            
            AlbumArt {
                width: 156
                height: 128
                
                source: root.mediaService?.albumArt ?? ""
            }
            
            Column {
                width: parent.width - 174
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                
                Text {
                    width: parent.width
                    
                    text: root.mediaService?.title || "Nothing playing"
                    color: "#ffffff"
                    font.pixelSize: 17
                    font.bold: true
                    
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    wrapMode: Text.NoWrap
                }
                
                Text {
                    width: parent.width
                    
                    text: root.mediaService?.artist || "Unknown artist"
                    color: Theme.muted
                    font.pixelSize: 13
                    
                    elide: Text.ElideRight
                    wrapMode: Text.NoWrap
                }
                
                Row {
                    spacing: 12
                    
                    // Previous
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 10
                        color: Theme.surfaceHover
                        
                        opacity: root.mediaService?.canPrevious ? 1.0 : 0.35
                        
                        Text {
                            anchors.centerIn: parent
                            text: "⏮"
                            color: "#ffffff"
                            font.pixelSize: 15
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            enabled: root.mediaService?.canPrevious ?? false
                            
                            onClicked: root.mediaService.previous()
                        }
                    }
                    
                    // Play / Pause
                    Rectangle {
                        width: 38
                        height: 32
                        radius: 10
                        color: Theme.coral
                        
                        opacity: root.mediaService?.canToggle ? 1.0 : 0.35
                        
                        Text {
                            anchors.centerIn: parent
                            
                            text: root.mediaService?.playing ? "Ⅱ" : "▶"
                            color: Theme.textOnAccent
                            font.pixelSize: 16
                            font.bold: true
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            enabled: root.mediaService?.canToggle ?? false
                            
                            onClicked: root.mediaService.togglePlaying()
                        }
                    }
                    
                    // Next
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 10
                        color: Theme.surfaceHover
                        
                        opacity: root.mediaService?.canNext ? 1.0 : 0.35
                        
                        Text {
                            anchors.centerIn: parent
                            text: "⏭"
                            color: "#ffffff"
                            font.pixelSize: 15
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            enabled: root.mediaService?.canNext ?? false
                            
                            onClicked: root.mediaService.next()
                        }
                    }
                }
                
                Column {
                    width: parent.width
                    spacing: 5
                    
                    Rectangle {
                        width: parent.width
                        height: 4
                        radius: 2
                        color: Theme.borderSubtle
                        
                        visible: root.mediaService?.lengthSupported ?? false
                        
                        Rectangle {
                            height: parent.height
                            radius: 2
                            
                            width: parent.width * (
                            root.mediaService?.length > 0
                            ? Math.max(0, Math.min(
                            1,
                            root.mediaService.position /
                            root.mediaService.length
                            ))
                            : 0
                            )
                            
                            color: Theme.coral
                        }
                    }
                    
                    Item {
                        width: parent.width
                        height: 14
                        visible: root.mediaService?.lengthSupported ?? false
                        
                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            
                            text: root.mediaService
                            ? root.mediaService.formatTime(root.mediaService.position)
                            : "0:00"
                            
                            color: Theme.muted
                            font.pixelSize: 10
                        }
                        
                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            
                            text: root.mediaService
                            ? root.mediaService.formatTime(root.mediaService.length)
                            : "0:00"
                            
                            color: Theme.muted
                            font.pixelSize: 10
                        }
                    }
                }
                
            }
        }
        
    }
}

// surfaces/Wallpaper/WallpaperSelector.qml
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../config"
import "../../config/LayoutPolicy.js" as LayoutPolicy

PanelWindow {
    id: root
    
    property var wallpaperService: null
    property bool outputAvailable: true
    property bool opened: false
    property string statusText: ""
    
    property string targetMonitor: ""
    
    readonly property string currentWallpaper:
    wallpaperService?.state?.monitorWallpapers?.[targetMonitor]
    || ""
    
    visible: outputAvailable && opened
    color: "transparent"
    readonly property var metrics: LayoutPolicy.wallpaper(screen?.width ?? width, screen?.height ?? 620)
    implicitHeight: root.metrics.windowHeight
    
    anchors {
        top: true
        left: true
        right: true
    }
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "iml-wallpaper-selector"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    
    mask: Region {
        item: popupCard
    }
    
    onOpenedChanged: {
        if (opened) {
            statusText = ""
            popupCard.forceActiveFocus()
        }
    }
    
    Timer {
        id: statusResetTimer
        interval: 3000
        repeat: false
        onTriggered: root.statusText = ""
    }
    
    Rectangle {
        id: popupCard
        
        width: root.metrics.width
        height: root.metrics.height
        radius: 24
        color: Theme.background
        
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
            topMargin: root.metrics.top
        }
        
        border.width: 1
        border.color: Theme.borderSubtle
        
        Keys.onEscapePressed: root.opened = false
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: popupCard.width < 560 ? Theme.spaceMd : 24
            spacing: 14
            
            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                
                ImLIconLabel {
                    iconSize: 24
                    iconName: "gallery"
                    text: "Wallpaper"
                    color: Theme.foreground
                    font.pixelSize: 18
                    font.bold: true
                }
                
                Item { Layout.fillWidth: true }
                
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: closeMouse.containsMouse ? Theme.surfaceAlt : "transparent"
                    
                    ImLIcon {
                        anchors.centerIn: parent
                        name: "close"
                        color: Theme.muted
                        size: 18
                    }
                    
                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.opened = false
                    }
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Theme.borderSubtle
            }
            
            // Toolbar
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                
                Text {
                    text: "Library"
                    visible: popupCard.width >= 360
                    color: Theme.muted
                    font.pixelSize: 13
                }
                
                Item { Layout.fillWidth: true }
                
                // Random
                Rectangle {
                    Layout.preferredWidth: 104
                    Layout.preferredHeight: 32
                    radius: 9
                    color: randomMouse.containsMouse ? Theme.coralLight : Theme.coral
                    
                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }
                    
                    ImLIconLabel {
                        anchors.centerIn: parent
                        iconSize: 18
                        iconName: "shuffle"
                        text: "Random"
                        color: Theme.textOnAccent
                        font.pixelSize: 12
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: randomMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        
                        onClicked: {
                            const accepted =
                            root.wallpaperService?.random
                            ?.randomWallpaper(root.targetMonitor) ?? false
                            
                            root.statusText = accepted
                            ? "Selecting random wallpaper..."
                            : (root.wallpaperService?.random?.error
                            || "Random selection failed")
                        }
                    }
                }
                
                // Refresh
                Rectangle {
                    Layout.preferredWidth: 92
                    Layout.preferredHeight: 32
                    radius: 9
                    color: refreshMouse.containsMouse ? Theme.surfaceActive : Theme.surfaceHover
                    
                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }
                    
                    ImLIconLabel {
                        anchors.centerIn: parent
                        iconSize: 18
                        iconName: "refresh"
                        text: "Refresh"
                        color: Theme.foreground
                        font.pixelSize: 12
                    }
                    
                    MouseArea {
                        id: refreshMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        
                        onClicked: {
                            root.statusText = "Refreshing library..."
                            root.wallpaperService?.manager?.refreshLibrary()
                            statusResetTimer.restart()
                        }
                    }
                }
            }
            
            // Wallpaper grid
            GridView {
                id: wallpaperGrid
                
                Layout.fillWidth: true
                Layout.fillHeight: true
                
                cellWidth: Math.max(1, Math.floor(width / LayoutPolicy.columns(width, 180, 3)))
                cellHeight: 130
                
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                
                model: root.wallpaperService?.library?.wallpapers ?? []
                
                delegate: Item {
                    id: wallpaperDelegate
                    
                    width: wallpaperGrid.cellWidth
                    height: wallpaperGrid.cellHeight
                    
                    required property string modelData
                    
                    readonly property bool isCurrent:
                    wallpaperDelegate.modelData === root.currentWallpaper
                    
                    Rectangle {
                        id: thumbnail
                        
                        width: Math.max(1, wallpaperGrid.cellWidth - 10)
                        height: 120
                        anchors.centerIn: parent
                        
                        radius: 12
                        color: Theme.surfaceAlt
                        
                        border.width: wallpaperDelegate.isCurrent ? 2 : 1
                        border.color: wallpaperDelegate.isCurrent
                        ? Theme.coral
                        : (thumbnailMouse.containsMouse ? Theme.border : Theme.borderSubtle)
                        
                        clip: true
                        
                        Image {
                            id: wallpaperImage
                            
                            anchors.fill: parent
                            source: "file://" + wallpaperDelegate.modelData
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            
                            Rectangle {
                                anchors.fill: parent
                                color: Theme.surface
                                visible: wallpaperImage.status !== Image.Ready
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: wallpaperImage.status === Image.Loading
                                    ? "Loading..."
                                    : "Image unavailable"
                                    color: Theme.muted
                                    font.pixelSize: 11
                                }
                            }
                        }
                        
                        // Bottom filename overlay
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            
                            height: 28
                            color: "#cc15171b"
                            
                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: 9
                                anchors.rightMargin: 9
                                
                                text: wallpaperDelegate.modelData.split("/").pop()
                                color: Theme.foreground
                                font.pixelSize: 10
                                
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideMiddle
                            }
                        }
                        
                        // Current wallpaper indicator
                        Rectangle {
                            visible: wallpaperDelegate.isCurrent
                            
                            width: 22
                            height: 22
                            radius: 11
                            
                            anchors {
                                top: parent.top
                                right: parent.right
                                margins: 7
                            }
                            
                            color: Theme.coral
                            
                            ImLIcon {
                                anchors.centerIn: parent
                                name: "check"
                                color: Theme.textOnAccent
                                size: 16
                            }
                        }
                        
                        MouseArea {
                            id: thumbnailMouse
                            
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            
                            onClicked: {
                                const accepted =
                                root.wallpaperService?.apply
                                ?.request(wallpaperDelegate.modelData, root.targetMonitor) ?? false
                                
                                root.statusText = accepted
                                ? "Applying wallpaper..."
                                : (root.wallpaperService?.apply?.error
                                || "Wallpaper apply failed")
                            }
                        }
                        
                        scale: thumbnailMouse.pressed ? 0.98
                        : (thumbnailMouse.containsMouse ? 1.025 : 1.0)
                        
                        Behavior on scale {
                            NumberAnimation {
                                duration: 120
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
            
            // Footer
            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: {
                        const library = root.wallpaperService?.library
                        
                        if (library?.scanning)
                        return "Scanning wallpaper library..."
                        
                        if (root.statusText.length > 0)
                        return root.statusText
                        
                        return (library?.count ?? 0) + " wallpapers"
                    }
                    
                    color: Theme.muted
                    font.pixelSize: 11
                }
                
                
                Text {
                    Layout.maximumWidth: Math.max(60, popupCard.width / 3)
                    elide: Text.ElideRight
                    text: root.targetMonitor || "No connected output"
                    color: Theme.subtle
                    font.pixelSize: 11
                }
            }
        }
    }
    
    Connections {
        target: root.wallpaperService?.apply ?? null
        
        function onApplied(path, monitor) {
            root.statusText = "Wallpaper applied successfully"
            statusResetTimer.restart()
        }
        
        function onApplyFailed(message) {
            root.statusText = message
            statusResetTimer.restart()
        }
    }
    
    IpcHandler {
        target: "wallpaper"
        
        function open() {
            root.opened = true
        }
        
        function close() {
            root.opened = false
        }
        
        function toggle() {
            root.opened = !root.opened
        }
    }
}

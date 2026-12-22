// surfaces/Launcher/AppGrid.qml
import QtQuick
import QtQuick.Controls
import "../../config"
import "../../config/LayoutPolicy.js" as LayoutPolicy

GridView {
    id: root
    
    property string searchQuery: ""
    property var apps: [] // Chứa danh sách app từ Shell Service
    
    signal appLaunched()
    
    // Lọc danh sách app theo từ khóa tìm kiếm
    model: {
        if (!searchQuery || searchQuery.trim() === "")
        return apps
        const q = searchQuery.toLowerCase()
        return apps.filter(app =>
        (app.name && app.name.toLowerCase().includes(q)) ||
        (app.genericName && app.genericName.toLowerCase().includes(q)) ||
        (app.comment && app.comment.toLowerCase().includes(q)) ||
        (app.id && app.id.toLowerCase().includes(q))
        )
    }
    
    // Thay phần delegate trong surfaces/Launcher/AppGrid.qml:
    cellWidth: Math.max(1, Math.floor(width / LayoutPolicy.columns(width, 136, 4)))
    cellHeight: 86
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    
    delegate: Item {
        required property var modelData
        required property int index
        
        width: root.cellWidth
        height: root.cellHeight
        
        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            radius: 12
            color: appMouse.containsMouse ? Theme.surfaceAlt : "transparent"
            border.width: 1
            border.color: appMouse.containsMouse ? Theme.surfaceHover : "transparent"
            
            Behavior on color { ColorAnimation { duration: 140 } }
            
            Column {
                anchors.centerIn: parent
                spacing: 6
                width: parent.width - 14
                
                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 32
                    height: 32
                    source: {
                        let iconName = modelData.icon || "application-x-executable"
                        return iconName.startsWith("/") ? "file://" + iconName : "image://icon/" + iconName
                    }
                    asynchronous: true
                    smooth: true
                }
                
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    text: modelData.name || "App"
                    color: appMouse.containsMouse ? Theme.coral : Theme.foreground
                    font.pixelSize: 11
                    font.bold: appMouse.containsMouse
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    
                    Behavior on color { ColorAnimation { duration: 140 } }
                }
            }
            
            MouseArea {
                id: appMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    modelData.execute()
                    root.appLaunched()
                }
            }
            
            scale: appMouse.pressed ? 0.96 : (appMouse.containsMouse ? 1.02 : 1.0)
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    }
}

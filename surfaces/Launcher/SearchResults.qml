import QtQuick
import "../../config"

Column {
    id: root
    
    property var results: []
    
    spacing: 4
    
    Repeater {
        model: root.results
        
        delegate: Rectangle {
            required property var modelData
            
            width: root.width
            height: 52
            radius: 10
            color: Theme.surfaceAlt
            
            Row {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12
                
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "◈"
                    color: Theme.muted
                    font.pixelSize: 18
                }
                
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name ?? "Unknown"
                    color: "#ffffff"
                    font.pixelSize: 14
                }
            }
        }
    }
}

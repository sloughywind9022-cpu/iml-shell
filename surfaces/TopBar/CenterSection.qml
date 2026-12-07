
import QtQuick
import "../../config"

Column {
    id: root
    
    property date currentTime: new Date()
    
    Timer {
        interval: 15000
        running: true
        repeat: true
        
        onTriggered: root.currentTime = new Date()
    }
    
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        
        text: Qt.formatDateTime(root.currentTime, "HH:mm")
        
        color: Theme.coral
        font.pixelSize: 17
        font.bold: true
    }
    
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        
        text: Qt.formatDateTime(root.currentTime, "ddd, dd MMM yyyy")
        
        color: Theme.muted
        font.pixelSize: 10
    }
}

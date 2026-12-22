import QtQuick
import "../../config"

Rectangle {
    id: root
    
    property alias text: searchInput.text
    signal accepted(string query)
    
    height: 48
    radius: 12
    color: Theme.surfaceAlt
    
    Row {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12
        
        ImLIcon {
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            color: Theme.muted
            size: 22
        }
        
        TextInput {
            id: searchInput
            
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 32
            color: "#ffffff"
            font.pixelSize: 15
            selectionColor: "#6688cc"
            selectByMouse: true
            clip: true
            
            text: ""
            onAccepted: root.accepted(text)
            
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search applications..."
                color: Theme.subtle
                font: searchInput.font
                visible: !searchInput.text && !searchInput.activeFocus
            }
        }
    }
}

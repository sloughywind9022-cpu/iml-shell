
import QtQuick
import "../../config"

Text {
    id: root
    
    property var runtime: null
    property string monitorName: ""
    
    text: runtime?.window?.titleFor(monitorName) || "Desktop"
    
    color: Theme.info
    font.pixelSize: 12
    font.weight: Font.Medium
    
    elide: Text.ElideRight
    maximumLineCount: 1
    
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignLeft
    
}

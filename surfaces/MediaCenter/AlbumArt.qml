
import QtQuick
import QtQuick.Effects
import "../../config"

Item {
    id: root
    
    property string source: ""
    
    width: 156
    height: 128
    
    Image {
        id: artwork
        
        anchors.fill: parent
        source: root.source
        
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        
        visible: false
    }
    
    Item {
        id: mask
        
        anchors.fill: parent
        layer.enabled: true
        visible: false
        
        Rectangle {
            anchors.fill: parent
            radius: 24
            color: "white"
        }
    }
    
    MultiEffect {
        anchors.fill: artwork
        source: artwork
        
        maskEnabled: true
        maskSource: mask
        
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
    
    ImLIcon {
        anchors.centerIn: parent
        
        name: "headphones"
        color: Theme.coral
        size: 56
        
        visible: artwork.status !== Image.Ready
    }
}

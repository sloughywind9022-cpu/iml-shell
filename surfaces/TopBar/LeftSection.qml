
import QtQuick
import QtQuick.Layouts
import "../../config"

RowLayout {
    id: root
    
    property var runtime: null
    
    spacing: 6
    
    Repeater {
        model: root.runtime?.workspace?.all ?? []
        
        delegate: Rectangle {
            required property var modelData
            
            readonly property bool isFocused:
            modelData.id === (root.runtime?.workspace?.focusedId ?? -1)
            
            Layout.preferredWidth: isFocused ? 34 : 28
            Layout.preferredHeight: 28
            
            radius: 8
            color: isFocused ? Theme.coral : Theme.surfaceAlt
            
            Text {
                anchors.centerIn: parent
                
                text: modelData.name
                color: parent.isFocused ? Theme.textOnAccent : Theme.foreground
                
                font.pixelSize: 12
                font.bold: true
            }
            
            MouseArea {
                anchors.fill: parent
                
                onClicked: {
                    root.runtime?.workspace?.activate(modelData.id)
                }
                
                onWheel: wheel => {
                    if (wheel.angleDelta.y > 0) {
                        root.runtime?.hyprland?.dispatch(
                        'hl.dsp.focus({ workspace = "r-1" })'
                        )
                    } else if (wheel.angleDelta.y < 0) {
                        root.runtime?.hyprland?.dispatch(
                        'hl.dsp.focus({ workspace = "r+1" })'
                        )
                    }
                    
                    wheel.accepted = true
                }
            }
            
            Behavior on color {
                ColorAnimation {
                    duration: 160
                }
            }
            
            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: 160
                }
            }
        }
    }
    WindowTitle {
        runtime: root.runtime
        
        Layout.preferredWidth: Math.min(implicitWidth, 300)
        Layout.minimumWidth: 60
        Layout.fillHeight: true
    }
}

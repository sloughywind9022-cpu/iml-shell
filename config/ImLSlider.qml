import QtQuick
import QtQuick.Controls

Slider {
    id: slider
    implicitHeight: 20
    hoverEnabled: true
    wheelEnabled: false
    opacity: enabled ? 1 : 0.45

    background: Rectangle {
        implicitWidth: 300
        implicitHeight: 10
        
        x: slider.leftPadding
        y: slider.topPadding
        + slider.availableHeight / 2 - height / 2
        
        width: slider.availableWidth
        height: implicitHeight
        radius: height / 2
        color: slider.pressed ? Theme.accentDark
        : slider.hovered ? Theme.accentDark : Theme.borderSubtle
        
        Behavior on color {
            ColorAnimation {
                duration: 200
                easing.type: Easing.InOutCubic
            }
        }
        
        Rectangle {
            width: slider.visualPosition * parent.width
            height: parent.height
            radius: height / 2
            
            color: slider.pressed ? Theme.accentDark
            : slider.hovered ? Theme.accentLight : Theme.accent
            
            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.InOutCubic
                }
            }
        }
    }
    
    handle: Rectangle {
        implicitWidth: 18
        implicitHeight: 18
        
        x: slider.leftPadding
        + slider.visualPosition
        * (slider.availableWidth - width)
        
        y: slider.topPadding
        + slider.availableHeight / 2 - height / 2
        
        width: implicitWidth
        height: implicitHeight
        radius: width / 2
        
        color: Theme.foreground
        border.width: 2
        border.color: slider.pressed ? Theme.accentDark
        : slider.hovered ? Theme.accentLight : Theme.accent
        
        Behavior on border.color {
            ColorAnimation {
                duration: 200
                easing.type: Easing.InOutCubic
            }
        }
        
        scale: slider.pressed ? 0.9
        : slider.hovered ? 1.2 : 1.0
        
        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: "#668ab4f8"
            opacity: slider.hovered ? 1 : 0
            
            Behavior on opacity {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
        }
        
        Behavior on scale {
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }
    }
    
    Behavior on value {
        enabled: !slider.pressed
        
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }
}


import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../../config"

Item {
    id: root
    
    property var runtime
    
    implicitWidth: parent ? parent.width : 0
    implicitHeight: brightnessContent.implicitHeight
    
    Column {
        id: brightnessContent
        
        width: parent.width
        spacing: 20
        
        Row {
            width: parent.width
            
            Text {
                text: (brightnessSlider.value < 30 ? "󰃞" :
                brightnessSlider.value < 70 ? "󰃟" : "󰃠")
                + "  Brightness"
                
                color: brightnessSlider.hovered ? Theme.accentLight : Theme.foreground
                
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                font.pixelSize: 14
                font.bold: true
            }
            
            Item {
                width: 1
                height: 1
            }
            
            Item {
                Layout.fillWidth: true
            }
            
            Text {
                text: root.runtime?.brightness?.available
                ? (root.runtime.brightness.lastError ? "Write failed" : Math.round(root.runtime.brightness.percent) + "%" + (root.runtime.brightness.canSet ? "" : " (RO)"))
                : "N/A"
                
                font.family: "monospace"
                horizontalAlignment: Text.AlignRight
                
                color: brightnessSlider.pressed ? Theme.accentDark
                : brightnessSlider.hovered ? Theme.accentLight : Theme.muted
                
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }
        
        Slider {
            id: brightnessSlider
            
            width: parent.width
            from: 1
            to: 100
            implicitHeight: 20
            
            enabled: root.runtime?.brightness?.canSet ?? false
            opacity: enabled ? 1 : 0.45
            value: root.runtime?.brightness?.percent ?? 0
            
            onMoved: {
                if (brightnessSlider.enabled && root.runtime)
                root.runtime.brightness.setBrightness(value)
            }
            
            WheelHandler {
                target: null
                enabled: brightnessSlider.enabled
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                
                onWheel: event => {
                    const step = event.angleDelta.y / 120 * (root.runtime?.settings?.brightnessStep ?? 5)
                    const nextValue = Math.max(
                    brightnessSlider.from,
                    Math.min(brightnessSlider.to, brightnessSlider.value + step)
                    )
                    
                    if (root.runtime)
                    root.runtime.brightness.setBrightness(nextValue)
                    
                    event.accepted = true
                }
            }
            
            Behavior on value {
                enabled: !brightnessSlider.pressed
                
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
            
            background: Rectangle {
                implicitWidth: 300
                implicitHeight: 10
                
                x: brightnessSlider.leftPadding
                y: brightnessSlider.topPadding
                + brightnessSlider.availableHeight / 2 - height / 2
                
                width: brightnessSlider.availableWidth
                height: implicitHeight
                radius: height / 2
                
                color: brightnessSlider.pressed ? Theme.accentDark
                : brightnessSlider.hovered ? Theme.accentDark : Theme.borderSubtle
                
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                Rectangle {
                    width: brightnessSlider.visualPosition * parent.width
                    height: parent.height
                    radius: height / 2
                    
                    color: brightnessSlider.pressed ? Theme.accentDark
                    : brightnessSlider.hovered ? Theme.accentLight : Theme.accent
                    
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
                
                x: brightnessSlider.leftPadding
                + brightnessSlider.visualPosition
                * (brightnessSlider.availableWidth - width)
                
                y: brightnessSlider.topPadding
                + brightnessSlider.availableHeight / 2 - height / 2
                
                width: implicitWidth
                height: implicitHeight
                radius: width / 2
                
                color: Theme.foreground
                border.width: 2
                
                border.color: brightnessSlider.pressed ? Theme.accentDark
                : brightnessSlider.hovered ? Theme.accentLight : Theme.accent
                
                Behavior on border.color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                scale: brightnessSlider.pressed ? 0.9
                : brightnessSlider.hovered ? 1.2 : 1.0
                
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -4
                    radius: width / 2
                    
                    color: "transparent"
                    border.width: 2
                    border.color: "#668ab4f8"
                    opacity: brightnessSlider.hovered ? 1 : 0
                    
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
        }
    }
}

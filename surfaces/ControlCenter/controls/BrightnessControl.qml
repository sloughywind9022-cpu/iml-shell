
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
        
        RowLayout {
            width: parent.width
            spacing: Theme.spaceSm
            
            ImLIconLabel {
                iconSize: 20
                iconName: "brightness"
                text: "Brightness"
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
        
        ImLSlider {
            id: brightnessSlider
            
            width: parent.width
            from: 1
            to: 100
            
            enabled: root.runtime?.brightness?.canSet ?? false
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
            
        }
    }
}

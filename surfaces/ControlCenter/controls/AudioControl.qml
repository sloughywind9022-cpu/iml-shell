
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

Item {
    id: root
    
    property var runtime
    
    implicitWidth: parent ? parent.width : 0
    implicitHeight: audioContent.implicitHeight
    
    Column {
        id: audioContent
        
        width: parent.width
        spacing: 20
        
        RowLayout {
            width: parent.width
            spacing: Theme.spaceSm
            
            ImLIconLabel {
                iconSize: 20
                iconName: IconPolicy.audioIcon(root.runtime?.audio?.available ?? false, root.runtime?.audio?.muted ?? false, root.runtime?.audio?.volumePercent ?? 0)
                text: "Volume"
                color: volumeSlider.hovered ? Theme.accentLight : Theme.foreground
                font.pixelSize: 14
                font.bold: true
                
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                MouseArea {
                    anchors.fill: parent
                    enabled: root.runtime?.audio?.available ?? false
                    cursorShape: Qt.PointingHandCursor
                    
                    onClicked: {
                        if (root.runtime)
                        root.runtime.audio.toggleMute()
                    }
                }
            }
            
            Item {
                Layout.fillWidth: true
            }
            
            Text {
                text: root.runtime?.audio?.available
                ? (root.runtime.audio.muted
                ? "Muted"
                : root.runtime.audio.volumePercent + "%")
                : "N/A"
                
                font.family: "monospace"
                horizontalAlignment: Text.AlignRight
                color: volumeSlider.pressed ? Theme.accentDark
                : volumeSlider.hovered ? Theme.accentLight : Theme.muted
                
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
            id: volumeSlider
            
            width: parent.width
            from: 0
            to: 100
            enabled: root.runtime?.audio?.available ?? false
            value: root.runtime?.audio?.available ? root.runtime.audio.volumePercent : 0
            
            onMoved: {
                if (root.runtime?.audio?.available)
                root.runtime.audio.setVolume(value / 100)
            }
            
            WheelHandler {
                enabled: volumeSlider.enabled
                target: null
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                
                onWheel: event => {
                    const step = event.angleDelta.y / 120 * (root.runtime?.settings?.volumeStep ?? 5)
                    const nextValue = Math.max(
                    volumeSlider.from,
                    Math.min(volumeSlider.to, volumeSlider.value + step)
                    )
                    
                    if (root.runtime)
                    root.runtime.audio.setVolume(nextValue / 100)
                    
                    event.accepted = true
                }
            }
            
        }
    }
}

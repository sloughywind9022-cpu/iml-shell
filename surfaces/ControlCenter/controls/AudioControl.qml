
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../../config"

Item {
    id: root
    
    property var runtime
    
    implicitWidth: parent ? parent.width : 0
    implicitHeight: audioContent.implicitHeight
    
    Column {
        id: audioContent
        
        width: parent.width
        spacing: 20
        
        Row {
            width: parent.width
            
            Text {
                text: root.runtime?.audio.muted
                ? "󰝟  Volume"
                : root.runtime?.audio.volumePercent < 30
                ? "󰕿  Volume"
                : root.runtime?.audio.volumePercent < 70
                ? "󰖀  Volume"
                : "󰕾  Volume"
                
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
        
        Slider {
            id: volumeSlider
            
            width: parent.width
            from: 0
            implicitHeight: 20
            to: 100
            enabled: root.runtime?.audio?.available ?? false
            opacity: enabled ? 1 : 0.45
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
            
            background: Rectangle {
                implicitWidth: 300
                implicitHeight: 10
                
                x: volumeSlider.leftPadding
                y: volumeSlider.topPadding
                + volumeSlider.availableHeight / 2 - height / 2
                
                width: volumeSlider.availableWidth
                height: implicitHeight
                radius: height / 2
                color: volumeSlider.pressed ? Theme.accentDark
                : volumeSlider.hovered ? Theme.accentDark : Theme.borderSubtle
                
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                Rectangle {
                    width: volumeSlider.visualPosition * parent.width
                    height: parent.height
                    radius: height / 2
                    
                    color: volumeSlider.pressed ? Theme.accentDark
                    : volumeSlider.hovered ? Theme.accentLight : Theme.accent
                    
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
                
                x: volumeSlider.leftPadding
                + volumeSlider.visualPosition
                * (volumeSlider.availableWidth - width)
                
                y: volumeSlider.topPadding
                + volumeSlider.availableHeight / 2 - height / 2
                
                width: implicitWidth
                height: implicitHeight
                radius: width / 2
                
                color: Theme.foreground
                border.width: 2
                border.color: volumeSlider.pressed ? Theme.accentDark
                : volumeSlider.hovered ? Theme.accentLight : Theme.accent
                
                Behavior on border.color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                }
                
                scale: volumeSlider.pressed ? 0.9
                : volumeSlider.hovered ? 1.2 : 1.0
                
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -4
                    radius: width / 2
                    color: "transparent"
                    border.width: 2
                    border.color: "#668ab4f8"
                    opacity: volumeSlider.hovered ? 1 : 0
                    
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
                enabled: !volumeSlider.pressed
                
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}

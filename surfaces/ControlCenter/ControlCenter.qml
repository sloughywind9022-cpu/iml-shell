// surfaces/ControlCenter/ControlCenter.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../config"

PopupWindow {
    id: root
    
    property var runtime
    property var anchorWindow
    property bool opened: false
    property var hoverHandler
    property string activeSubPopup: ""
    
    readonly property bool hasSubPopup: activeSubPopup !== ""
    readonly property bool anyHovered: mainHover.hovered || quickPopup.hovered || bridgeHover.hovered
    
    onAnyHoveredChanged: {
        if (root.hoverHandler)
        root.hoverHandler(anyHovered)
    }
    
    function toggleSubPopup(category) {
        activeSubPopup = (activeSubPopup === category) ? "" : category
    }
    
    property string pendingAction: ""
    
    function executeAction(action) {
        if (!root.runtime)
        return
        
        switch (action) {
            case "logout":
            root.runtime.sessionManager?.logout()
            break
            case "suspend":
            root.runtime.powerActions?.suspend()
            break
            case "reboot":
            root.runtime.powerActions?.reboot()
            break
            case "poweroff":
            root.runtime.powerActions?.poweroff()
            break
        }
    }
    
    function requestAction(action) {
        if (action === "reboot" || action === "poweroff") {
            pendingAction = action
            return
        }
        
        executeAction(action)
    }
    
    onOpenedChanged: {
        if (!opened)
        activeSubPopup = ""
    }
    
    anchor.window: root.anchorWindow
    anchor.rect.x: root.anchorWindow.width - width - 12
    anchor.rect.y: root.anchorWindow.height
    // Khi mở subpopup thì nở rộng thêm 330px sang bên trái, card chính vẫn ghim sát mép phải!
    implicitWidth: hasSubPopup ? 730 : 400
    implicitHeight: 600
    color: "transparent"
    visible: root.opened
    
    // Vùng cầu nối tàng hình 10px giữa QuickPopup và ControlCenter để chuột đi qua không bị đứt hover
    Item {
        x: 320
        y: 80
        width: 10
        height: 440
        visible: root.hasSubPopup
        HoverHandler { id: bridgeHover }
    }
    
    // Card phụ bên trái (chỉ hiện khi chuột phải vào tile)
    QuickPopup {
        id: quickPopup
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 80
        runtime: root.runtime
        activeCategory: root.activeSubPopup
    }
    
    // Card Control Center chính bên phải
    Rectangle {
        width: 400
        height: 600
        anchors.right: parent.right
        anchors.top: parent.top
        radius: 14
        color: Theme.surface
        border.width: 1
        border.color: Theme.borderSubtle
        opacity: root.opened ? 1 : 0
        
        HoverHandler {
            id: mainHover
        }
        
        Flickable {
            anchors.fill: parent
            anchors.margins: 18
            clip: true
            
            contentWidth: width
            contentHeight: contentColumn.implicitHeight
            
            Column {
                id: contentColumn
                width: parent.width
                spacing: 14
                
                Text {
                    text: "Control Center"
                    color: Theme.foreground
                    font.pixelSize: 20
                    font.bold: true
                }
                
                Text {
                    text: "ImL Shell"
                    color: Theme.muted
                    font.pixelSize: 12
                }
                
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.borderSubtle
                }
                
                Text {
                    text: "Quick Settings"
                    color: Theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                }
                
                Grid {
                    width: parent.width
                    columns: 2
                    spacing: 10
                    
                    NetworkControl {
                        runtime: root.runtime
                        onRightClicked: root.toggleSubPopup("network")
                    }
                    
                    BluetoothControl {
                        runtime: root.runtime
                        onRightClicked: root.toggleSubPopup("bluetooth")
                    }
                    
                    Repeater {
                        model: ["Audio", "Battery"]
                        
                        Rectangle {
                            required property string modelData
                            readonly property bool inhibitActive: modelData === "Battery" && (root.runtime?.inhibit?.active ?? false)
                            
                            width: (parent.width - 10) / 2
                            height: 76
                            radius: 15
                            color: {
                                if (modelData === "Audio" && root.runtime?.audio.available && !root.runtime.audio.muted)
                                return Theme.accentSurface;
                                if (modelData === "Battery")
                                return inhibitActive ? Theme.coralSubtle : (root.runtime?.battery.available ? Theme.accentSurface : Theme.surfaceAlt);
                                return Theme.surfaceAlt;
                            }
                            
                            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
                            
                            border.width: 1
                            border.color: tileMouse.pressed ? Theme.accentLight
                            : inhibitActive ? Theme.coral
                            : tileHover.hovered ? Theme.accent
                            : Theme.borderSubtle
                            
                            Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
                            
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                width: parent.width - anchors.leftMargin - anchors.rightMargin
                                text: {
                                    if (modelData === "Audio") {
                                        const audio = root.runtime?.audio;
                                        if (!audio || !audio.available) return "No Audio";
                                        if (audio.muted) return "Audio Muted";
                                        return audio.deviceName;
                                    }
                                    if (modelData === "Battery") {
                                        const batText = root.runtime?.battery.displayText ?? "Battery";
                                        return inhibitActive ? (batText + "\nKeep awake · " + root.runtime.inhibit.startedAt) : batText;
                                    }
                                    return modelData;
                                }
                                color: inhibitActive ? Theme.coral : Theme.foreground
                                font.pixelSize: 14
                                font.bold: true
                                elide: Text.ElideRight
                                maximumLineCount: 2
                            }
                            
                            HoverHandler { id: tileHover }
                            
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: "#ffffff"
                                opacity: tileMouse.pressed ? 0.12 : tileHover.hovered ? 0.06 : 0
                            }
                            
                            MouseArea {
                                id: tileMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                
                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        root.toggleSubPopup(modelData.toLowerCase())
                                    } else if (modelData === "Audio" && root.runtime) {
                                        root.runtime.audio.toggleMute()
                                    } else if (modelData === "Battery" && root.runtime?.inhibit) {
                                        root.runtime.inhibit.toggle(0)
                                    }
                                }
                            }
                            
                            scale: tileMouse.pressed ? 0.97 : tileHover.hovered ? 1.025 : 1.0
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        }
                    }
                }
                
                PowerControl {
                    width: parent.width
                    runtime: root.runtime
                }
                
                AudioControl {
                    width: parent.width
                    runtime: root.runtime
                }
                
                BrightnessControl {
                    width: parent.width
                    runtime: root.runtime
                }
                Column {
                    width: parent.width
                    spacing: 8
                    
                    Text {
                        text: "Quick Actions"
                        color: Theme.foreground
                        font.pixelSize: 13
                        font.bold: true
                    }
                    
                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 8
                        
                        Repeater {
                            model: [
                                { label: "Logout", action: "logout" },
                                { label: "Sleep", action: "suspend" },
                                { label: "Reboot", action: "reboot" },
                                { label: "Shutdown", action: "poweroff" }
                            ]
                            
                            Rectangle {
                                required property var modelData
                                
                                width: (parent.width - 8) / 2
                                height: 48
                                radius: 12
                                color: tileHover.hovered
                                ? Theme.accentSurface
                                : Theme.surfaceAlt
                                
                                border.width: 1
                                border.color: tileHover.hovered
                                ? Theme.accent
                                : Theme.borderSubtle
                                
                                Behavior on color {
                                    ColorAnimation { duration: 150 }
                                }
                                
                                Behavior on border.color {
                                    ColorAnimation { duration: 150 }
                                }
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: Theme.foreground
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                                
                                HoverHandler {
                                    id: tileHover
                                }
                                
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    enabled: !(root.runtime?.powerActions?.busy ?? false)
                                    
                                    onClicked: root.requestAction(modelData.action)
                                }
                                
                                scale: tileMouse.pressed ? 0.97 : 1.0
                                
                                MouseArea {
                                    id: tileMouse
                                    anchors.fill: parent
                                    enabled: false
                                }
                            }
                        }
                    }
                }
            }
            
            Behavior on opacity {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }
    }
}

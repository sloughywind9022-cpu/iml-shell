import QtQuick
import Quickshell
import "../../config"

PopupWindow {
    id: root
    
    property string osdType: "volume"
    property real value: 0
    property bool muted: false
    property string powerProfile: "balanced"
    property var panelWindow
    property bool animatingOut: false
    
    function showOSD() {
        animatingOut = false;
        visible = true;
        hideTimer.restart();
    }
    
    visible: false
    implicitWidth: 260
    implicitHeight: 80
    color: "transparent"
    
    anchor {
        window: panelWindow
        edges: Edges.Top
        gravity: Edges.Bottom
        
        margins {
            top: 50
        }
        
    }
    
    Rectangle {
        anchors.fill: parent
        opacity: root.animatingOut ? 0.0 : 1.0
        
        Behavior on opacity {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        radius: 16
        color: Theme.surface
        border.color: {
            if (root.osdType === "power") {
                if (root.powerProfile === "power-saver")
                return Theme.success;
                
                if (root.powerProfile === "performance")
                return Theme.warning;
                
                return Theme.accent;
            }
            
            return Theme.cyan;
        }
        border.width: 1
        
        Row {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14
            
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (root.osdType === "power") {
                        if (root.powerProfile === "power-saver")
                        return "󰌪";
                        
                        if (root.powerProfile === "performance")
                        return "󰓅";
                        
                        return "󰾅";
                    }
                    
                    if (root.osdType === "brightness")
                    return "󰃠";
                    
                    return root.muted ? "󰝟" : "󰕾";
                }
                color: "white"
                font.pixelSize: 26
            }
            
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 55
                spacing: 8
                
                Text {
                    text: {
                        
                        if (root.osdType === "power") {
                            if (root.powerProfile === "power-saver")
                            return "Power Saver";
                            
                            if (root.powerProfile === "performance")
                            return "Performance";
                            
                            return "Balanced";
                        }
                        
                        if (root.osdType === "brightness")
                        return "Brightness · " + Math.round(root.value * 100) + "%";
                        
                        if (root.muted)
                        return "Muted";
                        
                        return "Volume · " + Math.round(root.value * 100) + "%";
                        
                    }
                    color: "white"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    
                }
                
                Rectangle {
                    width: parent.width
                    height: 5
                    radius: 3
                    color: '#2a2144'
                    
                    Rectangle {
                        width: parent.width * (root.muted && root.osdType === "volume" ? 0 : Math.max(0, Math.min(1, root.value)))
                        height: parent.height
                        radius: 3
                        color: Theme.accent
                    }
                    visible: root.osdType !== "power"
                    
                }
                
            }
            
        }
        
    }
    
    Timer {
        id: hideTimer
        interval: 1800
        repeat: false
        
        onTriggered: {
            root.animatingOut = true;
            fadeTimer.restart();
        }
    }
    
    Timer {
        id: fadeTimer
        interval: 220
        repeat: false
        
        onTriggered: root.visible = false
    }
    
}

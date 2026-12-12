// surfaces/ControlCenter/views/QuickPopup.qml
import QtQuick
import QtQuick.Layouts
import "../../../config"
import "popups"

Rectangle {
    id: root
    
    property var runtime
    property string activeCategory: "" // "network" | "bluetooth" | "audio" | "battery" | ""
    readonly property bool hovered: subHover.hovered
    
    visible: activeCategory !== ""
    width: 320
    height: Math.min(540, Math.max(180, contentCol.implicitHeight + 36))
    radius: 14
    color: Theme.surface
    border.width: 1
    border.color: Theme.borderSubtle
    
    HoverHandler {
        id: subHover
    }
    
    ColumnLayout {
        id: contentCol
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 18
        }
        spacing: 12
        
        // ================= 1. NETWORK =================
        NetworkPopup {
            runtime: root.runtime
            visible: root.activeCategory === "network"
        }
        
        // ================= 2. BLUETOOTH =================
        BluetoothPopup {
            runtime: root.runtime
            visible: root.activeCategory === "bluetooth"
        }
        
        // ================= 3. AUDIO =================
        AudioPopup {
            runtime: root.runtime
            visible: root.activeCategory === "audio"
        }
        
        // ================= 4. BATTERY & KEEP AWAKE =================
        BatteryPopup {
            runtime: root.runtime
            visible: root.activeCategory === "battery"
        }
        
    }
}

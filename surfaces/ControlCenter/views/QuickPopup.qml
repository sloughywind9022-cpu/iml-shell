// surfaces/ControlCenter/views/QuickPopup.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../config"
import "popups"

Rectangle {
    id: root
    
    property var runtime
    property string activeCategory: "" // "network" | "bluetooth" | "audio" | "battery" | ""
    readonly property bool hovered: subHover.hovered
    property int maximumHeight: 540
    property bool showBack: false
    signal backRequested()
    onActiveCategoryChanged: if (scroll) scroll.contentY = 0
    
    visible: activeCategory !== ""
    width: 320
    height: Math.min(maximumHeight, 540, Math.max(180, contentCol.implicitHeight + 36))
    radius: 14
    color: Theme.surface
    border.width: 1
    border.color: Theme.borderSubtle
    
    HoverHandler {
        id: subHover
    }
    
    Flickable {
        id: scroll
        anchors.fill: parent
        anchors.margins: 18
        contentWidth: width
        contentHeight: contentCol.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ColumnLayout {
            id: contentCol
            width: scroll.width
            spacing: 12
            Button {
                visible: root.showBack
                Layout.fillWidth: true
                text: "Back"
                icon.source: Qt.resolvedUrl("../../../assets/icons/back.svg")
                icon.color: Theme.foreground
                onClicked: root.backRequested()
            }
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
}

// surfaces/Dashboard/NetworkPanel.qml
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../config/IconPolicy.js" as IconPolicy

RowLayout {
    id: root
    property var runtime: null
    property bool samplingActive: false
    onSamplingActiveChanged: if (!samplingActive) speedHistory = []
    readonly property var network: runtime?.network ?? null
    
    // Buffer 8 điểm lịch sử cho biểu đồ cột sóng mini
    property var speedHistory: []
    
    readonly property real dlSpeed: Number(network?.downloadSpeed ?? 0)
    readonly property real ulSpeed: Number(network?.uploadSpeed ?? 0)
    readonly property real maxHist: Math.max(0.05, ...speedHistory)
    
    Timer {
        interval: 1000
        repeat: true
        running: root.samplingActive && root.visible
        onTriggered: {
            if (!root.network?.speedAvailable) {
                root.speedHistory = []
                return
            }
            const total = root.dlSpeed + root.ulSpeed
            const next = [...root.speedHistory, total]
            if (next.length > 8)
            next.shift()
            root.speedHistory = next
        }
    }
    
    spacing: 12
    
    // Icon loại kết nối (Ethernet vs Wi-Fi)
    ImLIcon {
        name: IconPolicy.networkIcon(root.network?.ethernetConnected ?? false, root.network?.wifiEnabled ?? false, root.network?.connected ?? false)
        color: root.network?.connected ? "#5de4c7" : "#ff6b6b"
        size: 20
    }
    
    // Tên mạng (SSID / Wired)
    Text {
        text: root.network?.ethernetConnected ? "Wired connection"
            : root.network?.networkName || "No active connection"
        color: "#e6e9ef"
        font.pixelSize: 12
        font.bold: true
        elide: Text.ElideRight
        Layout.maximumWidth: 150
    }
    
    // Trạng thái / % sóng Wi-Fi
    Text {
        text: root.network?.wifiConnected && !root.network.ethernetConnected
        ? `Wi-Fi · ${root.network.signalPercent}%`
        : (root.network?.status ?? "Disconnected")
        color: "#9aa4b2"
        font.pixelSize: 11
    }
    
    // TODO: Move position bindings from the component to the Loader.
    //       Check all uses of 'parent' inside the root element of the component.
    Component {
        id: component_Rectangle
        Rectangle {
            width: 1; height: 12; color: "#343b4a" }
    }
    Loader {
        id: loader_Rectangle
        sourceComponent: component_Rectangle
    }
    
    
    // Tốc độ Download / Upload giữ nguyên kiểu số thực .toFixed(2) MB/s từ service gốc
    Text {
        text: root.network?.speedAvailable ? `↓ ${root.dlSpeed.toFixed(2)} MB/s` : "↓ N/A"
        color: "#5de4c7"
        font.pixelSize: 11
        font.bold: true
    }
    
    Text {
        text: root.network?.speedAvailable ? `↑ ${root.ulSpeed.toFixed(2)} MB/s` : "↑ N/A"
        color: "#ff6b6b"
        font.pixelSize: 11
        font.bold: true
    }
    
    Item { Layout.fillWidth: true }
    
    // Biểu đồ cột sóng mini phản hồi theo dlSpeed + ulSpeed
    Row {
        spacing: 2
        Layout.alignment: Qt.AlignVCenter
        Repeater {
            model: 8
            Rectangle {
                required property int index
                readonly property real val: index < root.speedHistory.length ? root.speedHistory[index] : 0
                width: 3
                height: Math.max(3, Math.min(16, Math.round((val / root.maxHist) * 16)))
                color: val > 0 ? "#5de4c7" : "#343b4a"
                radius: 1.5
                
                Behavior on height {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}

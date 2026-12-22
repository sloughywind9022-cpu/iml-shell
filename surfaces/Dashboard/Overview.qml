// surfaces/Dashboard/Overview.qml
import QtQuick
import QtQuick.Layouts
import "../../config"

RowLayout {
    id: root
    property var runtime
    spacing: 12
    
    QtObject {
        id: theme
        readonly property color blue: "#89b4fa"
        readonly property color borderSubtle: "#45475a"
        readonly property color foreground: "#cdd6f4"
        readonly property color muted: "#a6adc8"
    }
    
    ImLIconLabel {
        iconSize: 18
        iconName: "monitor"
        text: "Overview"
        color: theme.blue
        font.pixelSize: 12
        font.bold: true
    }
    
    Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 12; color: theme.borderSubtle }
    
    Text {
        text: "Uptime: " + (root.runtime?.uptime?.formatted ?? "2h 14m")
        color: theme.foreground
        font.pixelSize: 11
    }
    
    Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 12; color: theme.borderSubtle }
    
    Text {
        text: "Kernel: 6.18.7-cachyos" // Có thể gán nếu có runtime.uname
        color: theme.foreground
        font.pixelSize: 11
    }
    
    Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 12; color: theme.borderSubtle }
    
    Text {
        text: "Distro: CachyOS"
        color: theme.muted
        font.pixelSize: 11
    }
}

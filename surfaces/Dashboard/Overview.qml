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
        text: "Uptime: " + (root.runtime?.uptime?.formatted ?? "N/A")
        color: theme.foreground
        font.pixelSize: 11
    }
    
    Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 12; color: theme.borderSubtle }
    
    Text {
        text: "Kernel: " + (root.runtime?.systemIdentity?.kernelRelease || "N/A")
        color: theme.foreground
        font.pixelSize: 11
    }
    
    Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 12; color: theme.borderSubtle }
    
    Text {
        text: "Distro: " + (root.runtime?.systemIdentity?.distroName || "N/A")
        color: theme.muted
        font.pixelSize: 11
    }
}

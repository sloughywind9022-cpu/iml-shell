// surfaces/ControlCenter/views/QuickSettings.qml
import QtQuick
import "../../../config"
import "../tiles"

Column {
    id: root
    property var runtime
    signal subPopupRequested(string category)
    spacing: 14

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
            onRightClicked: root.subPopupRequested("network")
        }
    
        BluetoothControl {
            runtime: root.runtime
            onRightClicked: root.subPopupRequested("bluetooth")
        }
    
        AudioTile {
            runtime: root.runtime
            onRightClicked: root.subPopupRequested("audio")
        }

        BatteryTile {
            runtime: root.runtime
            onRightClicked: root.subPopupRequested("battery")
        }
    }
}

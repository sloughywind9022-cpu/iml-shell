// surfaces/ControlCenter/views/QuickSettings.qml
import QtQuick
import "../../../config"
import "../tiles"

Column {
    id: root
    property var runtime
    signal subPopupRequested(string category)
    readonly property int animationPadding: 10
    spacing: 14

    Text {
        text: "Quick Settings"
        color: Theme.foreground
        font.pixelSize: 14
        font.bold: true
    }

    Item {
        width: parent.width
        height: settingsGrid.implicitHeight + 2 * root.animationPadding

        Grid {
            id: settingsGrid
            width: parent.width - 2 * root.animationPadding
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.animationPadding
            columns: 2
            spacing: 14

            NetworkControl {
                width: (parent.width - parent.spacing) / 2
                runtime: root.runtime
                onRightClicked: root.subPopupRequested("network")
            }

            BluetoothControl {
                width: (parent.width - parent.spacing) / 2
                runtime: root.runtime
                onRightClicked: root.subPopupRequested("bluetooth")
            }

            AudioTile {
                width: (parent.width - parent.spacing) / 2
                runtime: root.runtime
                onRightClicked: root.subPopupRequested("audio")
            }

            BatteryTile {
                width: (parent.width - parent.spacing) / 2
                runtime: root.runtime
                onRightClicked: root.subPopupRequested("battery")
            }
        }
    }
}

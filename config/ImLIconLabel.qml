import QtQuick

Item {
    id: root
    property alias text: label.text
    property alias color: label.color
    property alias font: label.font
    property string iconName: "info"
    property int iconSize: Theme.iconSmall
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    Row {
        id: content
        spacing: Theme.spaceXs
        ImLIcon {
            name: root.iconName
            color: label.color
            size: root.iconSize
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: label
            color: Theme.foreground
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}

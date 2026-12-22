import QtQuick
import QtQuick.Layouts
import "../../../../config"

ImLListRow {
    id: row
    property string deviceLabel: ""
    signal activated()
    Layout.fillWidth: true
    height: 34
    radius: 8


    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 10
        spacing: 8
        Item {
            implicitWidth: 18
            implicitHeight: 18
            ImLIcon {
                anchors.centerIn: parent
                name: "check"
                color: Theme.coral
                size: 18
                visible: row.selected
            }
            Rectangle {
                anchors.centerIn: parent
                width: 10; height: 10; radius: 5
                color: "transparent"
                border.width: 1
                border.color: Theme.muted
                visible: !row.selected
            }
        }
        Text {
            Layout.fillWidth: true
            text: row.deviceLabel
            color: Theme.foreground; font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: row.activated()
    }
}

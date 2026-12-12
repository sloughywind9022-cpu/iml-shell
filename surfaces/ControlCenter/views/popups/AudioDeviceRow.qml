import QtQuick
import QtQuick.Layouts
import "../../../../config"

Rectangle {
    id: row
    property bool selected: false
    property string deviceLabel: ""
    signal activated()
    Layout.fillWidth: true
    height: 34
    radius: 8
    color: row.selected ? Theme.accentSurface : Theme.surfaceAlt

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 10
        spacing: 8
        Text {
            text: row.selected ? "◉" : "○"
            color: row.selected ? Theme.coral : Theme.muted
            font.pixelSize: 14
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

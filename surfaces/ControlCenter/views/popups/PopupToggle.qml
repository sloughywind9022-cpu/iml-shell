import QtQuick
import "../../../../config"

Rectangle {
    id: root
    property bool checked: false
    signal toggleRequested()

    width: 44; height: 24; radius: 12
    color: checked ? Theme.coral : Theme.borderSubtle
    Behavior on color { ColorAnimation { duration: 150 } }

    Rectangle {
        width: 18; height: 18; radius: 9; y: 3
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? Theme.textOnAccent : Theme.foregroundMuted
        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleRequested()
    }
}

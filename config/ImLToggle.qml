import QtQuick

Rectangle {
    id: toggle
    property bool checked: false
    property bool showCheck: false
    signal toggleRequested()
    implicitWidth: 44
    implicitHeight: 24
    radius: height / 2
    color: checked ? Theme.coral : Theme.borderSubtle
    opacity: enabled ? 1 : 0.45
    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

    Rectangle {
        width: Math.max(0, toggle.height - 6)
        height: width
        radius: width / 2
        y: 3
        x: toggle.checked ? toggle.width - width - 3 : 3
        color: toggle.checked ? Theme.textOnAccent : Theme.foregroundMuted
        Behavior on x { NumberAnimation { duration: Theme.motionFast; easing.type: Easing.OutCubic } }
        ImLIcon {
            anchors.centerIn: parent
            name: "check"
            size: 14
            color: Theme.coral
            visible: toggle.showCheck && toggle.checked
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.toggleRequested()
    }
}

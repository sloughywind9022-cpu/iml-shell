import QtQuick

Rectangle {
    id: tile
    property string label: ""
    property string iconName: "info"
    property color iconColor: Theme.foreground
    property color labelColor: Theme.foreground
    property bool selected: false
    property bool emphasized: false
    property bool primaryEnabled: true
    property int labelLines: 1
    signal primaryClicked()
    signal rightClicked()

    implicitWidth: 170
    implicitHeight: 76
    radius: 15
    color: emphasized ? Theme.coralSubtle : selected ? Theme.accentSurface : Theme.surfaceAlt
    border.width: 1
    border.color: tileMouse.pressed ? Theme.accentLight : emphasized ? Theme.coral : tileHover.hovered ? Theme.accent : Theme.borderSubtle
    Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

    ImLIcon {
        id: tileIcon
        anchors.left: parent.left
        anchors.leftMargin: Theme.spaceMd
        anchors.verticalCenter: parent.verticalCenter
        name: tile.iconName
        size: Theme.iconMedium
        color: tile.iconColor
    }
    Text {
        anchors.left: tileIcon.right
        anchors.leftMargin: Theme.spaceSm
        anchors.right: parent.right
        anchors.rightMargin: Theme.spaceMd
        anchors.verticalCenter: parent.verticalCenter
        text: tile.label
        color: tile.labelColor
        font.pixelSize: 14
        font.bold: true
        wrapMode: tile.labelLines > 1 ? Text.Wrap : Text.NoWrap
        elide: Text.ElideRight
        maximumLineCount: tile.labelLines
    }
    HoverHandler { id: tileHover }
    Rectangle {
        anchors.fill: parent
        radius: tile.radius
        color: "#ffffff"
        opacity: tileMouse.pressed ? 0.12 : tileHover.hovered ? 0.06 : 0
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: tileMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) tile.rightClicked()
            else if (tile.primaryEnabled) tile.primaryClicked()
        }
    }
    scale: tileMouse.pressed ? 0.97 : tileHover.hovered ? 1.025 : 1.0
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
}

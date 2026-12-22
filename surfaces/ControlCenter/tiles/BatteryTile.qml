import QtQuick
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

Rectangle {
    id: root
    property var runtime
    signal rightClicked()
    readonly property bool inhibitActive: root.runtime?.inhibit?.active ?? false

    width: (parent.width - 10) / 2
    height: 76
    radius: 15
    color: inhibitActive ? Theme.coralSubtle : (root.runtime?.battery.available ? Theme.accentSurface : Theme.surfaceAlt)
    Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

    border.width: 1
    border.color: tileMouse.pressed ? Theme.accentLight
        : inhibitActive ? Theme.coral : tileHover.hovered ? Theme.accent : Theme.borderSubtle
    Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

    ImLIcon {
        id: tileIcon
        anchors.left: parent.left
        anchors.leftMargin: Theme.spaceMd
        anchors.verticalCenter: parent.verticalCenter
        name: root.inhibitActive ? "coffee-hot" : IconPolicy.batteryIcon(root.runtime?.battery?.available ?? false, root.runtime?.battery?.percentageInt ?? 0, root.runtime?.battery?.status ?? "")
        size: Theme.iconMedium
        color: root.inhibitActive ? Theme.coral : Theme.foreground
    }
    Text {
        anchors.left: tileIcon.right
        anchors.leftMargin: Theme.spaceSm
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 12
        text: {
            const batText = root.runtime?.battery.displayText ?? "Battery";
            return inhibitActive ? (batText + "\nKeep awake · " + root.runtime.inhibit.startedAt) : batText;
        }
        color: inhibitActive ? Theme.coral : Theme.foreground
        font.pixelSize: 14
        font.bold: true
        elide: Text.ElideRight
        maximumLineCount: 2
    }

    HoverHandler { id: tileHover }
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "#ffffff"
        opacity: tileMouse.pressed ? 0.12 : tileHover.hovered ? 0.06 : 0
    }
    MouseArea {
        id: tileMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                root.rightClicked()
            } else {
                if (root.runtime?.inhibit) root.runtime.inhibit.toggle(0)
            }
        }
    }
    scale: tileMouse.pressed ? 0.97 : tileHover.hovered ? 1.025 : 1.0
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
}

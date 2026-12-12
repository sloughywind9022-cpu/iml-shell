import QtQuick
import "../../../config"

Rectangle {
    id: root
    property var runtime
    signal rightClicked()
    
    width: (parent.width - 10) / 2
    height: 76
    radius: 15
    color: root.runtime?.audio.available && !root.runtime.audio.muted ? Theme.accentSurface : Theme.surfaceAlt
    Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
    
    border.width: 1
    border.color: tileMouse.pressed ? Theme.accentLight
    : tileHover.hovered ? Theme.accent : Theme.borderSubtle
    Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
    
    Text {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 12
        width: parent.width - anchors.leftMargin - anchors.rightMargin
        text: {
            const audio = root.runtime?.audio;
            if (!audio || !audio.available) return "No Audio";
            if (audio.muted) return "Audio Muted";
            return audio.deviceName;
        }
        color: Theme.foreground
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
                if (root.runtime) root.runtime.audio.toggleMute()
            }
        }
    }
    scale: tileMouse.pressed ? 0.97 : tileHover.hovered ? 1.025 : 1.0
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
}

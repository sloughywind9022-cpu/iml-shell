import QtQuick
import QtQuick.Controls
import "../../../config"

Column {
    id: actionsRoot
    property var runtime
    property string pendingAction: ""
    signal actionRequested(string action)
    signal actionConfirmed()
    signal actionCancelled()
    width: parent.width
    spacing: 8

    Text {
        text: "Quick Actions"
        color: Theme.foreground
        font.pixelSize: 13
        font.bold: true
    }

    Grid {
        visible: actionsRoot.pendingAction === ""
        width: parent.width
        columns: 2
        spacing: 8

        Repeater {
            model: [
                { label: "Logout", action: "logout" },
                { label: "Sleep", action: "suspend" },
                { label: "Reboot", action: "reboot" },
                { label: "Shutdown", action: "poweroff" }
            ]

            Rectangle {
                required property var modelData

                width: (parent.width - 8) / 2
                height: 48
                radius: 12
                color: tileHover.hovered
                ? Theme.accentSurface
                : Theme.surfaceAlt

                border.width: 1
                border.color: tileHover.hovered
                ? Theme.accent
                : Theme.borderSubtle

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Behavior on border.color {
                    ColorAnimation { duration: 150 }
                }

                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: Theme.foreground
                    font.pixelSize: 12
                    font.bold: true
                }

                HoverHandler {
                    id: tileHover
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: !(actionsRoot.runtime?.powerActions?.busy ?? false)

                    onClicked: actionsRoot.actionRequested(modelData.action)
                }

                scale: tileMouse.pressed ? 0.97 : 1.0

                MouseArea {
                    id: tileMouse
                    anchors.fill: parent
                    enabled: false
                }
            }
        }
    }
    Column {
        visible: actionsRoot.pendingAction === "reboot"
                 || actionsRoot.pendingAction === "poweroff"
        width: parent.width
        spacing: 8

        Text {
            width: parent.width
            text: actionsRoot.pendingAction === "reboot"
                  ? "Restart the computer? Unsaved work may be lost."
                  : "Shut down the computer? Unsaved work may be lost."
            wrapMode: Text.WordWrap
            color: Theme.coralLight
            font.pixelSize: 12
        }

        Row {
            width: parent.width
            spacing: 8

            Button {
                width: (parent.width - 8) / 2
                height: 40
                text: "Cancel"
                onClicked: actionsRoot.actionCancelled()
            }

            Button {
                width: (parent.width - 8) / 2
                height: 40
                text: actionsRoot.pendingAction === "reboot" ? "Reboot" : "Shutdown"
                enabled: !(actionsRoot.runtime?.powerActions?.busy ?? false)
                onClicked: actionsRoot.actionConfirmed()
            }
        }
    }

    Text {
        width: parent.width
        visible: text.length > 0
        text: actionsRoot.runtime?.powerActions?.lastError ?? ""
        color: Theme.danger
        wrapMode: Text.WordWrap
        font.pixelSize: 11
    }

}

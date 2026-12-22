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

    Row {
        visible: actionsRoot.pendingAction === ""
        width: parent.width
        spacing: Theme.spaceSm

        Repeater {
            model: [
                { label: "Sleep", iconName: "sleep", action: "suspend" },
                { label: "Logout", iconName: "logout", action: "logout" },
                { label: "Restart", iconName: "restart", action: "reboot" },
                { label: "Shutdown", iconName: "shutdown", action: "poweroff" }
            ]
            Button {
                id: actionButton
                required property var modelData
                width: Math.max(0, (actionsRoot.width - 3 * Theme.spaceSm) / 4)
                height: Theme.powerButtonHeight
                padding: 0
                hoverEnabled: true
                enabled: !!actionsRoot.runtime && !(actionsRoot.runtime?.powerActions?.busy ?? false)
                Accessible.name: modelData.label
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: modelData.label
                onClicked: actionsRoot.actionRequested(modelData.action)

                background: Rectangle {
                    radius: Theme.radiusMd
                    color: actionButton.hovered ? Theme.accentSurface : Theme.surfaceAlt
                    border.width: 1
                    border.color: actionButton.activeFocus || actionButton.hovered ? Theme.accent : Theme.borderSubtle
                    opacity: actionButton.enabled ? 1 : 0.5
                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                }
                contentItem: Item {
                    ImLIcon {
                        anchors.centerIn: parent
                        name: actionButton.modelData.iconName
                        size: Theme.iconMedium
                        color: actionButton.modelData.action === "poweroff" ? Theme.danger : Theme.foreground
                        opacity: actionButton.enabled ? 1 : 0.45
                    }
                }
                scale: pressed ? 0.97 : 1.0
                Behavior on scale { NumberAnimation { duration: Theme.motionFast } }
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
                Accessible.name: "Cancel power action"
                onClicked: actionsRoot.actionCancelled()
            }

            Button {
                width: (parent.width - 8) / 2
                height: 40
                text: actionsRoot.pendingAction === "reboot" ? "Reboot" : "Shutdown"
                enabled: !!actionsRoot.runtime && !(actionsRoot.runtime?.powerActions?.busy ?? false)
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

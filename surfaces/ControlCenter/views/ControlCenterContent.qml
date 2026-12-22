import QtQuick
import "../../../config"
import "../controls"

Flickable {
    id: content
    property var runtime
    property string pendingAction: ""
    signal subPopupRequested(string category)
    signal actionRequested(string action)
    signal actionConfirmed()
    signal actionCancelled()
    clip: true
    contentWidth: width
    contentHeight: contentColumn.implicitHeight
    boundsBehavior: Flickable.StopAtBounds

    onPendingActionChanged: {
        if (pendingAction !== "") Qt.callLater(function() {
            if (content.visible && content.pendingAction !== "")
                content.contentY = Math.max(0, Math.min(quickActions.y, content.contentHeight - content.height))
        })
    }

    Column {
        id: contentColumn
        width: content.width
        spacing: 14
        Text {
            text: "Control Center"
            color: Theme.foreground
            font.pixelSize: 20
            font.bold: true
        }
        Text {
            text: "ImL Shell"
            color: Theme.muted
            font.pixelSize: 12
        }
        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
        QuickSettings {
            width: parent.width
            runtime: content.runtime
            onSubPopupRequested: category => content.subPopupRequested(category)
        }
        PowerControl { width: parent.width; runtime: content.runtime }
        AudioControl { width: parent.width; runtime: content.runtime }
        BrightnessControl { width: parent.width; runtime: content.runtime }
        QuickActions {
            id: quickActions
            width: parent.width
            runtime: content.runtime
            pendingAction: content.pendingAction
            onActionRequested: action => content.actionRequested(action)
            onActionConfirmed: content.actionConfirmed()
            onActionCancelled: content.actionCancelled()
        }
    }
}

// surfaces/ControlCenter/ControlCenter.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../config"
import "views"
import "../../config/LayoutPolicy.js" as LayoutPolicy
import "../../config/InteractionPolicy.js" as InteractionPolicy

PopupWindow {
    id: root
    
    property var runtime
    property var anchorWindow
    property bool opened: false
    property var hoverHandler
    property string activeSubPopup: ""
    
    readonly property bool hasSubPopup: activeSubPopup !== ""
    readonly property bool anyHovered: (mainCard.visible && mainHover.hovered) || (quickPopup.visible && quickPopup.hovered) || (bridge.visible && bridgeHover.hovered)
    
    onAnyHoveredChanged: {
        if (root.hoverHandler)
        root.hoverHandler(anyHovered)
    }
    
    function toggleSubPopup(category) {
        root.cancelAction()
        activeSubPopup = (activeSubPopup === category) ? "" : category
    }
    
    property string pendingAction: ""
    
    function executeAction(action) {
        if (!root.runtime || !root.opened || root.runtime?.powerActions?.busy || !InteractionPolicy.knownAction(action))
            return
        
        switch (action) {
            case "logout":
            root.runtime.sessionManager?.logout()
            break
            case "suspend":
            root.runtime.powerActions?.suspend()
            break
            case "reboot":
            root.runtime.powerActions?.reboot()
            break
            case "poweroff":
            root.runtime.powerActions?.poweroff()
            break
        }
    }
    
    function requestAction(action) {
        if (!root.runtime || !InteractionPolicy.canRequest(action, root.opened, root.runtime?.powerActions?.busy ?? false, root.pendingAction))
            return
        if (action === "reboot" || action === "poweroff") {
            pendingAction = action
            return
        }
        
        executeAction(action)
    }
    
    function cancelAction() {
        root.pendingAction = ""
    }

    function confirmAction() {
        const action = root.pendingAction
        root.cancelAction()
        if (!root.runtime || !InteractionPolicy.canConfirm(action, root.opened, root.runtime?.powerActions?.busy ?? false))
            return
        root.executeAction(action)
    }

    onOpenedChanged: {
        if (!opened) {
            activeSubPopup = ""
            root.cancelAction()
        }
    }
    
    readonly property var metrics: LayoutPolicy.control(anchorWindow?.width ?? 0, anchorWindow?.screen?.height ?? 720, anchorWindow?.height ?? 0)
    readonly property int panelWidth: metrics.panelWidth
    readonly property int panelHeight: metrics.panelHeight
    readonly property int popupGap: 10
    readonly property bool sidePopup: hasSubPopup && metrics.side
    anchor.window: root.anchorWindow
    anchor.rect.x: Math.max(0, (root.anchorWindow?.width ?? 0) - width - 12)
    anchor.rect.y: root.anchorWindow?.height ?? 0
    implicitWidth: panelWidth + (sidePopup ? metrics.popupWidth + popupGap : 0)
    implicitHeight: panelHeight
    color: "transparent"
    visible: root.opened && !!root.anchorWindow && panelWidth > 0 && panelHeight > 0

    Item {
        id: bridge
        x: quickPopup.width
        y: root.metrics.popupTop
        width: root.popupGap
        height: quickPopup.height
        visible: root.sidePopup
        HoverHandler { id: bridgeHover }
    }

    QuickPopup {
        id: quickPopup
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: root.metrics.popupTop
        width: root.metrics.popupWidth
        maximumHeight: Math.max(0, root.panelHeight - root.metrics.popupTop)
        showBack: !root.sidePopup
        runtime: root.runtime
        activeCategory: root.activeSubPopup
        onBackRequested: root.activeSubPopup = ""
    }

    Rectangle {
        id: mainCard
        width: root.panelWidth
        height: root.panelHeight
        visible: !root.hasSubPopup || root.sidePopup
        anchors.right: parent.right
        anchors.top: parent.top
        radius: 14
        color: Theme.surface
        border.width: 1
        border.color: Theme.borderSubtle
        opacity: root.opened ? 1 : 0
        HoverHandler { id: mainHover }

        ControlCenterContent {
            anchors.fill: parent
            anchors.margins: Theme.spaceLg
            runtime: root.runtime
            pendingAction: root.pendingAction
            onSubPopupRequested: category => root.toggleSubPopup(category)
            onActionRequested: action => root.requestAction(action)
            onActionConfirmed: root.confirmAction()
            onActionCancelled: root.cancelAction()
        }
    }
}

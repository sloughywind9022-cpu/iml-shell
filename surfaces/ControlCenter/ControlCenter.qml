// surfaces/ControlCenter/ControlCenter.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../config"
import "views"
import "controls"

PopupWindow {
    id: root
    
    property var runtime
    property var anchorWindow
    property bool opened: false
    property var hoverHandler
    property string activeSubPopup: ""
    
    readonly property bool hasSubPopup: activeSubPopup !== ""
    readonly property bool anyHovered: mainHover.hovered || quickPopup.hovered || bridgeHover.hovered
    
    onAnyHoveredChanged: {
        if (root.hoverHandler)
        root.hoverHandler(anyHovered)
    }
    
    function toggleSubPopup(category) {
        activeSubPopup = (activeSubPopup === category) ? "" : category
    }
    
    property string pendingAction: ""
    
    function executeAction(action) {
        if (!root.runtime)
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

        if (!root.opened || (action !== "reboot" && action !== "poweroff"))
            return

        root.pendingAction = ""

        if (root.runtime?.powerActions?.busy)
            return

        root.executeAction(action)
    }

    onOpenedChanged: {
        if (!opened) {
            activeSubPopup = ""
            root.cancelAction()
        }
    }
    
    anchor.window: root.anchorWindow
    anchor.rect.x: root.anchorWindow.width - width - 12
    anchor.rect.y: root.anchorWindow.height
    // Khi mở subpopup thì nở rộng thêm 330px sang bên trái, card chính vẫn ghim sát mép phải!
    readonly property int panelWidth: 450
    readonly property int popupGap: 10
    implicitWidth: panelWidth + (hasSubPopup ? quickPopup.width + popupGap : 0)
    implicitHeight: 600
    color: "transparent"
    visible: root.opened
    
    // Vùng cầu nối tàng hình 10px giữa QuickPopup và ControlCenter để chuột đi qua không bị đứt hover
    Item {
        x: quickPopup.width
        y: 80
        width: root.popupGap
        height: 440
        visible: root.hasSubPopup
        HoverHandler { id: bridgeHover }
    }
    
    // Card phụ bên trái (chỉ hiện khi chuột phải vào tile)
    QuickPopup {
        id: quickPopup
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 80
        runtime: root.runtime
        activeCategory: root.activeSubPopup
    }
    
    // Card Control Center chính bên phải
    Rectangle {
        width: root.panelWidth
        height: 600
        anchors.right: parent.right
        anchors.top: parent.top
        radius: 14
        color: Theme.surface
        border.width: 1
        border.color: Theme.borderSubtle
        opacity: root.opened ? 1 : 0
        
        HoverHandler {
            id: mainHover
        }
        
        Flickable {
            anchors.fill: parent
            anchors.margins: 18
            clip: true
            
            contentWidth: width
            contentHeight: contentColumn.implicitHeight
            
            Column {
                id: contentColumn
                width: parent.width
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
                
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.borderSubtle
                }
                
                QuickSettings {
                    width: parent.width
                    runtime: root.runtime
                    onSubPopupRequested: category => root.toggleSubPopup(category)
                }
                
                PowerControl {
                    width: parent.width
                    runtime: root.runtime
                }
                
                AudioControl {
                    width: parent.width
                    runtime: root.runtime
                }
                
                BrightnessControl {
                    width: parent.width
                    runtime: root.runtime
                }
                QuickActions {
                    width: parent.width
                    runtime: root.runtime
                    pendingAction: root.pendingAction
                    onActionRequested: action => root.requestAction(action)
                    onActionConfirmed: root.confirmAction()
                    onActionCancelled: root.cancelAction()
                }
            }
            
            Behavior on opacity {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }
    }
}

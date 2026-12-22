// surfaces/Dashboard/Dashboard.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../config"
import "../../config/LayoutPolicy.js" as LayoutPolicy
import "../../config/PollPolicy.js" as PollPolicy

PanelWindow {
    id: root
    
    property var runtime
    property bool outputAvailable: true
    property bool opened: false
    property bool fadingOut: false
    readonly property var layout: LayoutPolicy.dashboard(width, height)
    readonly property bool resourcesActive: PollPolicy.resources(opened, layout.compact, dashboardContent.showResources)
    onOutputAvailableChanged: {
        if (!outputAvailable) {
            hideTimer.stop()
            opened = false
            fadingOut = false
        }
    }
    
    visible: outputAvailable && (opened || fadingOut)
    color: "transparent"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "iml-dashboard"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    
    IpcHandler {
        target: "dashboard"
        
        function toggle() {
            if (root.opened)
            root.closeDashboard()
            else
            root.openDashboard()
        }
        
        function open() { root.openDashboard() }
        function close() { root.closeDashboard() }
    }
    
    function openDashboard() {
        if (!root.outputAvailable) return
        hideTimer.stop()
        fadingOut = false
        opened = true
        dashboardContent.focusSearch()
    }
    
    function closeDashboard() {
        if (!opened) return
        fadingOut = true
        opened = false
        hideTimer.restart()
    }
    
    Timer {
        id: hideTimer
        interval: 200
        onTriggered: root.fadingOut = false
    }
    
    // Backdrop làm tối nền phía sau
    Rectangle {
        anchors.fill: parent
        color: Theme.backdrop
        opacity: root.opened ? 0.72 : 0
        
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        
        MouseArea {
            anchors.fill: parent
            onClicked: root.closeDashboard()
        }
    }
    
    // Card Dashboard căn giữa cân đối, chừa TopBar phía trên
    Rectangle {
        id: dashboardCard
        
        width: root.layout.width
        height: root.layout.height
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.layout.offset
        
        radius: 20
        color: "#eb1a1d24"
        border.width: 1
        border.color: "#28ffffff"
        
        opacity: root.opened ? 1.0 : 0.0
        scale: root.opened ? 1.0 : 0.97
        
        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuint }
        }
        
        // Consume empty card clicks without closing the dashboard backdrop.
        MouseArea { anchors.fill: parent; onClicked: mouse => { mouse.accepted = true } }
        DashboardContent {
            id: dashboardContent
            anchors.fill: parent
            runtime: root.runtime
            opened: root.opened
            enabled: root.opened
            compact: root.layout.compact
            focus: root.opened
            onCloseRequested: root.closeDashboard()
        }
    }
}

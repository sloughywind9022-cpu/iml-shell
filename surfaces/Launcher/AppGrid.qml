// surfaces/Launcher/AppGrid.qml
import QtQuick
import QtQuick.Controls
import "../../config"
import "../../config/LayoutPolicy.js" as LayoutPolicy
import "../../config/InteractionPolicy.js" as InteractionPolicy

GridView {
    id: root
    
    property string searchQuery: ""
    property var apps: [] // Chứa danh sách app từ Shell Service
    
    signal appLaunched()
    signal searchFocusRequested()
    signal escapeRequested()

    readonly property int columnCount: LayoutPolicy.columns(width, 136, 4)
    activeFocusOnTab: true
    keyNavigationEnabled: false
    currentIndex: -1
    highlight: null

    function activateIndex(index) {
        if (!root.enabled || !InteractionPolicy.validIndex(index, root.count))
            return
        const entry = root.model[index]
        if (!entry || typeof entry.execute !== "function")
            return
        entry.execute()
        root.appLaunched()
    }

    function focusFromSearch() {
        if (!root.enabled || root.count === 0) return
        root.currentIndex = 0
        root.forceActiveFocus()
        root.positionViewAtIndex(root.currentIndex, GridView.Contain)
    }

    function navigate(direction) {
        const next = InteractionPolicy.move(root.currentIndex, root.count, root.columnCount, direction)
        root.currentIndex = next
        if (next >= 0) root.positionViewAtIndex(next, GridView.Contain)
    }

    onModelChanged: currentIndex = -1
    onActiveFocusChanged: {
        if (activeFocus && count > 0 && !InteractionPolicy.validIndex(currentIndex, count))
            navigate("home")
    }

    Keys.onPressed: event => {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier | Qt.ShiftModifier)) return
        switch (event.key) {
            case Qt.Key_Left: root.navigate("left"); break
            case Qt.Key_Right: root.navigate("right"); break
            case Qt.Key_Up:
                if (root.currentIndex < root.columnCount) root.searchFocusRequested()
                else root.navigate("up")
                break
            case Qt.Key_Down: root.navigate("down"); break
            case Qt.Key_Home: root.navigate("home"); break
            case Qt.Key_End: root.navigate("end"); break
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (!event.isAutoRepeat) root.activateIndex(root.currentIndex)
                break
            case Qt.Key_Escape: root.escapeRequested(); break
            default: return
        }
        event.accepted = true
    }
    
    // Lọc danh sách app theo từ khóa tìm kiếm
    model: {
        if (!searchQuery || searchQuery.trim() === "")
        return apps
        const q = searchQuery.toLowerCase()
        return apps.filter(app =>
        (app.name && app.name.toLowerCase().includes(q)) ||
        (app.genericName && app.genericName.toLowerCase().includes(q)) ||
        (app.comment && app.comment.toLowerCase().includes(q)) ||
        (app.id && app.id.toLowerCase().includes(q))
        )
    }
    
    // Thay phần delegate trong surfaces/Launcher/AppGrid.qml:
    cellWidth: Math.max(1, Math.floor(width / columnCount))
    cellHeight: 86
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    
    delegate: Item {
        required property var modelData
        required property int index
        readonly property bool keyboardSelected: root.activeFocus && root.currentIndex === index
        
        width: root.cellWidth
        height: root.cellHeight
        
        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            radius: 12
            color: appMouse.containsMouse || keyboardSelected ? Theme.surfaceAlt : "transparent"
            border.width: 1
            border.color: keyboardSelected ? Theme.coral : (appMouse.containsMouse ? Theme.surfaceHover : "transparent")
            
            Behavior on color { ColorAnimation { duration: 140 } }
            
            Column {
                anchors.centerIn: parent
                spacing: 6
                width: parent.width - 14
                
                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 32
                    height: 32
                    source: {
                        let iconName = modelData.icon || "application-x-executable"
                        return iconName.startsWith("/") ? "file://" + iconName : "image://icon/" + iconName
                    }
                    asynchronous: true
                    smooth: true
                }
                
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    text: modelData.name || "App"
                    color: appMouse.containsMouse ? Theme.coral : Theme.foreground
                    font.pixelSize: 11
                    font.bold: appMouse.containsMouse
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    
                    Behavior on color { ColorAnimation { duration: 140 } }
                }
            }
            
            MouseArea {
                id: appMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.currentIndex = index
                    root.activateIndex(index)
                }
            }
            
            scale: appMouse.pressed ? 0.96 : (appMouse.containsMouse ? 1.02 : 1.0)
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    }
}

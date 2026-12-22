// surfaces/Launcher/Launcher.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../config"

ColumnLayout {
    id: root
    
    property var runtime
    signal appLaunched()
    signal escaped()
    
    spacing: 12
    
    function forceFocus() {
        searchField.forceFocus()
    }
    
    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        
        ImLIconLabel {
            iconSize: 18
            iconName: "menu"
            text: "Launcher"
            color: Theme.foreground
            font.pixelSize: 13
            font.bold: true
        }
        
        Item { Layout.fillWidth: true }
        
        Text {
            text: appGrid.count + " apps"
            color: Theme.muted
            font.pixelSize: 11
        }
    }
    
    // Input tìm kiếm
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 38
        radius: 10
        color: Theme.surfaceAlt
        border.width: 1
        border.color: searchField.activeFocus ? Theme.coral : Theme.borderSubtle
        
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8
            
            ImLIcon {
                name: "search"
                color: Theme.subtle
                size: 18
            }
            
            TextInput {
                id: searchField
                Layout.fillWidth: true
                color: Theme.foreground
                font.pixelSize: 13
                selectByMouse: true
                clip: true
                
                property string placeholderText: "Search applications..."
                Text {
                    text: parent.placeholderText
                    color: Theme.subtle
                    font.pixelSize: 13
                    visible: parent.text.length === 0
                }
                
                function forceFocus() {
                    searchField.forceActiveFocus()
                }
                
                Keys.onEscapePressed: root.escaped()
                Keys.onReturnPressed: {
                    if (appGrid.count > 0) {
                        const firstApp = appGrid.model[0]
                        if (firstApp) {
                            firstApp.execute()
                            root.appLaunched()
                        }
                    }
                }
            }
        }
    }
    
    // Grid danh sách App lấy trực tiếp từ DesktopEntries của Quickshell
    AppGrid {
        id: appGrid
        Layout.fillWidth: true
        Layout.fillHeight: true
        apps: {
            const raw = DesktopEntries.applications?.values ?? root.runtime?.apps ?? []
            const list = []
            for (let i = 0; i < raw.length; i++) {
                const entry = raw[i]
                if (entry && !entry.noDisplay)
                list.push(entry)
            }
            list.sort((a, b) => (a.name || "").localeCompare(b.name || ""))
            return list
        }
        searchQuery: searchField.text
        onAppLaunched: root.appLaunched()
    }
}

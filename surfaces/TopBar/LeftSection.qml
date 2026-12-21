
import QtQuick
import QtQuick.Layouts
import "../../config"

RowLayout {
    id: root
    
    property var runtime: null
    property string monitorName: ""
    signal dashboardToggleRequested()
    
    spacing: 6

    // Provisional ImL brand mark and launcher shortcut.
    Rectangle {
        Layout.preferredWidth: 32
        Layout.preferredHeight: 32
        radius: 8
        color: logoMouse.pressed ? Theme.surfaceActive : logoMouse.containsMouse ? Theme.surfaceHover : "transparent"
        Accessible.role: Accessible.Button
        Accessible.name: "Toggle Dashboard"
        Accessible.onPressAction: root.dashboardToggleRequested()

        Image {
            id: logoMark
            anchors.centerIn: parent
            width: 28
            height: 28
            source: "../../assets/images/iml-logo.png"
            fillMode: Image.PreserveAspectCrop
            clip: true
            sourceSize.height: 96
            smooth: true
            mipmap: true
        }

        Text {
            anchors.centerIn: parent
            visible: logoMark.status === Image.Error || logoMark.status === Image.Null
            text: "ImL"
            color: Theme.coral
            font.pixelSize: 12
            font.bold: true
        }

        MouseArea {
            id: logoMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dashboardToggleRequested()
        }
    }

    Repeater {
        model: root.runtime?.workspace?.orderedIds ?? []
        
        delegate: Rectangle {
            required property var modelData
            readonly property var record: root.runtime?.workspace?.record(modelData) ?? null
            visible: record !== null
            
            readonly property bool isFocused:
            record?.focused ?? false
            
            Layout.preferredWidth: Math.min(116, Math.max(isFocused ? 34 : 28, workspaceLabel.implicitWidth + 12))
            Layout.preferredHeight: 28
            
            radius: 8
            color: isFocused ? Theme.coral : record?.active ? Theme.accentSurface : Theme.surfaceAlt
            border.width: !isFocused && (record?.urgent || record?.active) ? 1 : 0
            border.color: record?.urgent ? Theme.coral : Theme.accent
            
            Text {
                id: workspaceLabel
                anchors.fill: parent
                anchors.margins: 6
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: record?.label ?? ""
                color: parent.isFocused ? Theme.textOnAccent
                    : record?.occupied === false && !record?.active ? Theme.muted : Theme.foreground
                
                font.pixelSize: 12
                font.bold: true
            }
            
            MouseArea {
                anchors.fill: parent
                
                cursorShape: record?.canActivate ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (record?.canActivate)
                        root.runtime?.workspace?.activate(modelData)
                }
                onWheel: wheel => {
                    if (wheel.angleDelta.y === 0) return
                    wheel.accepted = root.runtime?.workspace?.cycle(wheel.angleDelta.y > 0 ? -1 : 1) ?? false
                }
            }
            
            Behavior on color {
                ColorAnimation {
                    duration: 160
                }
            }
            
            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: 160
                }
            }
        }
    }
    WindowTitle {
        runtime: root.runtime
        monitorName: root.monitorName
        
        Layout.preferredWidth: Math.min(implicitWidth, 300)
        Layout.minimumWidth: 60
        Layout.fillHeight: true
    }
}

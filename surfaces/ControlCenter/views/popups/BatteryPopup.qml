import QtQuick
import QtQuick.Layouts
import "../../../../config"

ColumnLayout {
    Layout.fillWidth: true
    spacing: 12
    id: root
    property var runtime

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        // Vòng tròn icon tách cà phê
        Rectangle {
            width: 42
            height: 42
            radius: 21
            color: (root.runtime?.inhibit?.active ?? false) ? Theme.coral : Theme.surfaceAlt

            Text {
                anchors.centerIn: parent
                text: (root.runtime?.inhibit?.active ?? false) ? "󰅶" : "󰾪"
                color: (root.runtime?.inhibit?.active ?? false) ? Theme.textOnAccent : Theme.foregroundMuted
                font.pixelSize: 20
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: root.runtime?.inhibit?.titleText ?? "Keep awake"
                color: Theme.foreground
                font.pixelSize: 15
                font.bold: true
            }

            Text {
                text: root.runtime?.inhibit?.subtitleText ?? "Allowing sleep mode"
                color: Theme.muted
                font.pixelSize: 12
            }
        }

        // Công tắc gạt đồng bộ
        Rectangle {
            readonly property bool checked: root.runtime?.inhibit?.active ?? false
            width: 46
            height: 26
            radius: 13
            color: checked ? Theme.coral : Theme.borderSubtle

            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                width: 20
                height: 20
                radius: 10
                y: 3
                x: parent.checked ? parent.width - width - 3 : 3
                color: parent.checked ? Theme.textOnAccent : Theme.foregroundMuted

                Text {
                    anchors.centerIn: parent
                    text: parent.parent.checked ? "✓" : ""
                    color: Theme.coral
                    font.pixelSize: 11
                    font.bold: true
                }

                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.inhibit?.toggle()
            }
        }
    }

    // Pill badge "Active since HH:mm" khi đang bật
    Rectangle {
        visible: (root.runtime?.inhibit?.active ?? false) && (root.runtime?.inhibit?.badgeText ?? "") !== ""
        height: 28
        implicitWidth: sinceText.implicitWidth + 24
        radius: 14
        color: Theme.surfaceAlt
        border.width: 1
        border.color: Theme.borderSubtle

        Text {
            id: sinceText
            anchors.centerIn: parent
            text: root.runtime?.inhibit?.badgeText ?? ""
            color: Theme.foregroundMuted
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }
}

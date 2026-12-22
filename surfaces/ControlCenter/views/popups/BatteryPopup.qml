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

            ImLIcon {
                anchors.centerIn: parent
                name: (root.runtime?.inhibit?.active ?? false) ? "coffee-hot" : "coffee-empty"
                color: (root.runtime?.inhibit?.active ?? false) ? Theme.textOnAccent : Theme.foregroundMuted
                size: 26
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
        ImLToggle {
            checked: root.runtime?.inhibit?.active ?? false
            enabled: !!root.runtime?.inhibit
            width: 46
            height: 26
            showCheck: true
            onToggleRequested: root.runtime?.inhibit?.toggle()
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

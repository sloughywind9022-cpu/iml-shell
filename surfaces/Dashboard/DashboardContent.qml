import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Launcher"
import "../../config"

FocusScope {
    id: content
    property var runtime
    property bool compact: false
    property bool opened: false
    property bool showResources: false
    signal closeRequested()

    function focusSearch() {
        showResources = false
        Qt.callLater(function() {
            if (content.opened && content.visible && !content.showResources)
                launcher.forceFocus()
        })
    }
    Keys.onEscapePressed: content.closeRequested()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: content.compact ? Theme.spaceMd : 22
        spacing: content.compact ? Theme.spaceSm : Theme.spaceLg

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Dashboard"
                color: Theme.coral
                font.pixelSize: 20
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 15
                color: closeMouse.containsMouse ? Theme.surfaceAlt : "transparent"
                ImLIcon {
                    name: "close"
                    color: Theme.foregroundMuted
                    size: 20
                    anchors.centerIn: parent
                }
                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: content.closeRequested()
                }
            }
        }

        RowLayout {
            visible: content.compact
            Layout.fillWidth: true
            spacing: Theme.spaceSm
            Button {
                Layout.fillWidth: true
                text: "Apps"
                highlighted: !content.showResources
                onClicked: content.focusSearch()
            }
            Button {
                Layout.fillWidth: true
                text: "System"
                highlighted: content.showResources
                onClicked: {
                    content.showResources = true
                    content.forceActiveFocus()
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 22
            ResourcePanel {
                samplingActive: content.opened && (!content.compact || content.showResources)
                runtime: content.runtime
                visible: !content.compact || content.showResources
                Layout.preferredWidth: 400
                Layout.minimumWidth: 0
                Layout.fillWidth: content.compact
                Layout.fillHeight: true
                Layout.minimumHeight: 0
            }
            Rectangle {
                visible: !content.compact
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: "#26ffffff"
            }
            Launcher {
                id: launcher
                runtime: content.runtime
                visible: !content.compact || !content.showResources
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                Layout.minimumHeight: 0
                onAppLaunched: content.closeRequested()
                onEscaped: content.closeRequested()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#26ffffff"
        }
        Flickable {
            id: footer
            Layout.fillWidth: true
            Layout.preferredHeight: footerRow.implicitHeight + 2
            contentWidth: Math.max(width, footerRow.implicitWidth)
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            interactive: contentWidth > width
            RowLayout {
                id: footerRow
                width: footer.contentWidth
                height: footer.height
                spacing: 20
                NetworkPanel {
                    samplingActive: content.opened
                    runtime: content.runtime
                    Layout.fillWidth: true
                }
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 14
                    color: Theme.borderSubtle
                }
                Overview { runtime: content.runtime }
            }
        }
    }
}

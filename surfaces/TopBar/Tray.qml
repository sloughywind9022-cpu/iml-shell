import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import "../../config"

Item {
    id: root

    property bool expanded: false
    property var panelWindow

    visible: SystemTray.items.values.length > 0
    implicitWidth: expanded ? content.implicitWidth : 22
    implicitHeight: 28

    HoverHandler {
        onHoveredChanged: root.expanded = hovered
    }

    RowLayout {
        id: content

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Item {
            Layout.preferredWidth: 22
            Layout.preferredHeight: 28

            ImLIcon {
                anchors.centerIn: parent
                name: "expand"
                color: Theme.coral
                size: 20
                rotation: root.expanded ? -90 : 90

                Behavior on rotation {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }

                }

            }

        }

        Repeater {
            model: SystemTray.items

            delegate: Item {
                id: entry

                required property var modelData

                Layout.preferredWidth: root.expanded ? 20 : 0
                Layout.preferredHeight: 20
                visible: root.expanded

                Image {
                    anchors.fill: parent
                    source: modelData.icon
                    sourceSize.width: 20
                    sourceSize.height: 20
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                MouseArea {
                    function openMenu() {
                        const item = entry.modelData;
                        console.log("[Tray]", item.id, "hasMenu:", item.hasMenu, "panelWindow:", !!root.panelWindow);
                        if (!item.hasMenu || !root.panelWindow)
                            return ;

                        const pos = entry.mapToItem(null, 0, entry.height);
                        item.display(root.panelWindow, pos.x, pos.y);
                    }

                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        const item = modelData;
                        if (mouse.button === Qt.RightButton) {
                            openMenu();
                        } else if (mouse.button === Qt.LeftButton) {
                            if (item.onlyMenu)
                                openMenu();
                            else
                                item.activate();
                        }
                    }
                }

            }

        }

    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }

    }

}

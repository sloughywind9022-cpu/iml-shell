import QtQuick

Rectangle {
    id: row
    property bool selected: false
    property bool hovered: false
    property color normalColor: Theme.surfaceAlt
    property color hoverColor: Theme.surfaceHover
    implicitHeight: 36
    radius: 10
    color: selected ? Theme.accentSurface : hovered ? hoverColor : normalColor
}

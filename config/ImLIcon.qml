import QtQuick
import QtQuick.Effects
import "IconPolicy.js" as IconPolicy

Item {
    id: root
    property string name: "info"
    property color color: Theme.foreground
    property int size: Theme.iconMedium
    implicitWidth: size
    implicitHeight: size

    // Use the SVG alpha as a mask, independent of its black source ink.
    Image {
        id: glyph
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/icons/" + IconPolicy.resolve(root.name) + ".svg")
        sourceSize.width: Math.max(32, Math.ceil(root.width * 2))
        sourceSize.height: Math.max(32, Math.ceil(root.height * 2))
        fillMode: Image.PreserveAspectFit
        cache: true
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: glyph
        brightness: 1.0
        colorization: 1.0
        colorizationColor: root.color
        visible: glyph.status === Image.Ready
    }
    Text {
        anchors.centerIn: parent
        text: "?"
        color: root.color
        font.pixelSize: Math.max(10, root.size * 0.75)
        visible: glyph.status === Image.Error
    }
}

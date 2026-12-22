import QtQuick
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

ImLTile {
    id: root
    property var runtime
    readonly property bool inhibitActive: root.runtime?.inhibit?.active ?? false
    emphasized: inhibitActive
    iconColor: inhibitActive ? Theme.coral : Theme.foreground
    labelColor: iconColor
    selected: !!(root.runtime?.battery?.available ?? false)
    primaryEnabled: !!root.runtime?.inhibit
    iconName: root.inhibitActive ? "coffee-hot" : IconPolicy.batteryIcon(root.runtime?.battery?.available ?? false, root.runtime?.battery?.percentageInt ?? 0, root.runtime?.battery?.status ?? "")
    labelLines: 2
    label: {
        const batText = root.runtime?.battery?.displayText ?? "Battery";
        return inhibitActive ? (batText + "\nKeep awake · " + root.runtime.inhibit.startedAt) : batText;
    }
    onPrimaryClicked: root.runtime.inhibit.toggle(0)
}

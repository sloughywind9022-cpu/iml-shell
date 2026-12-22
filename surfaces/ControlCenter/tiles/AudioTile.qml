import QtQuick
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

ImLTile {
    id: root
    property var runtime
    selected: !!(root.runtime?.audio?.available && !root.runtime.audio.muted)
    primaryEnabled: root.runtime?.audio?.available ?? false
    iconName: IconPolicy.audioIcon(root.runtime?.audio?.available ?? false, root.runtime?.audio?.muted ?? false, root.runtime?.audio?.volumePercent ?? 0)
    labelLines: 2
    label: {
        const audio = root.runtime?.audio;
        if (!audio || !audio.available) return "No Audio";
        if (audio.muted) return "Audio Muted";
        return audio.deviceName;
    }
    onPrimaryClicked: root.runtime.audio.toggleMute()
}

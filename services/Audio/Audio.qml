
import QtQuick
import Quickshell.Services.Pipewire

QtObject {
    id: service
    
    readonly property var sink:
    Pipewire.defaultAudioSink
    
    // Bind the default output device
    property PwObjectTracker tracker:
    PwObjectTracker {
        objects: [service.sink]
    }
    
    readonly property bool available:
    Pipewire.ready && sink !== null
    
    readonly property real volume:
    available ? (sink.audio?.volume ?? 0) : 0
    
    readonly property int volumePercent:
    Math.round(volume * 100)
    
    readonly property bool muted:
    available ? (sink.audio?.muted ?? false) : false
    
    readonly property string deviceName:
    sink?.description ?? sink?.name ?? "No audio device"
    
    readonly property string status: {
        if (!available)
        return "Unavailable"
        
        if (muted)
        return "Muted"
        
        return "Volume: " + volumePercent + "%"
    }
    function toggleMute() {
        if (available && sink.audio)
        sink.audio.muted = !sink.audio.muted;
    }
    function setVolume(value) {
        if (available && sink.audio)
        sink.audio.volume = Math.max(0, Math.min(1, value));
    }
    // mini popup
    readonly property var nodes: Pipewire.nodes?.values ?? []
    readonly property var sinks: nodes.filter(n => n.isSink && !n.isStream)
    readonly property var sources: nodes.filter(n => !n.isSink && n.audio !== null && !n.isStream)
    readonly property var source: Pipewire.defaultAudioSource
    
    property PwObjectTracker sourceTracker: PwObjectTracker {
        objects: [service.source, ...service.sinks, ...service.sources]
    }
    
    function setDefaultSink(node) {
        if (node)
        Pipewire.preferredDefaultAudioSink = node
    }
    
    function setDefaultSource(node) {
        if (node)
        Pipewire.preferredDefaultAudioSource = node
    }
    
}
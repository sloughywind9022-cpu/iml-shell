//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import "core"
import "surfaces/ControlCenter"
import "surfaces/OSD"
import "surfaces/TopBar"
import "surfaces/Dashboard"
import "surfaces/MediaCenter"
import "services/Notifications"
import "surfaces/Wallpaper"

PanelWindow {
    id: root
    
    property Shell runtime
    readonly property var targetScreen: runtime?.monitor?.selectedScreen ?? null
    readonly property bool hasScreen: targetScreen !== null
    screen: targetScreen
    visible: hasScreen
    onTargetScreenChanged: {
        if (controlCenter) controlCenter.opened = false
        controlPinned = false
        if (osd) osd.visible = false
    }
    property bool controlPinned: false
    property bool mediaPinned: false
    property bool suppressMediaHover: false
    readonly property bool mediaHoverActive: topBar.centerHovered || mediaCenter.hovered
    onMediaHoverActiveChanged: if (!mediaHoverActive) suppressMediaHover = false
    
    
    implicitHeight: 64
    color: "transparent"
    
    anchors {
        top: true
        left: true
        right: true
    }
    
    TopBar {
        id: topBar
        
        anchors.fill: parent
        runtime: root.runtime
        panelWindow: root
        monitorName: root.runtime?.monitor?.selectedMonitorName ?? ""
        controlPopup: controlCenter
        controlPinned: root.controlPinned
        onNotificationToggleRequested: notificationCenter.historyOpened = !notificationCenter.historyOpened
        onDashboardToggleRequested: {
            if (!root.hasScreen) return
            if (dashboard.opened) dashboard.closeDashboard()
            else dashboard.openDashboard()
        }
    }

    MediaCenter {
        id: mediaCenter
        
        mediaService: root.runtime.media
        screen: root.targetScreen
        
        opened: root.hasScreen && (root.mediaPinned || (root.mediaHoverActive && !root.suppressMediaHover))
    }
    
    WallpaperSelector {
        id: wallpaperSelector
        wallpaperService: root.runtime.wallpaper
        screen: root.targetScreen
        outputAvailable: root.hasScreen
        targetMonitor: root.runtime?.monitor?.selectedMonitorName ?? ""
    }
    
    Dashboard {
        id: dashboard
        runtime: root.runtime
        screen: root.targetScreen
        outputAvailable: root.hasScreen
    }
    
    ControlCenter {
        id: controlCenter
        hoverHandler: function(hovered) { topBar.handleControlHover(hovered) }
        
        anchorWindow: root
        runtime: root.runtime
    }
    
    NotificationCenter {
        id: notificationCenter
        runtime: root.runtime
        screen: root.targetScreen
        outputAvailable: root.hasScreen
    }
    
    OSD {
        id: osd
        
        panelWindow: root
        osdType: "volume"
        value: root.runtime.audio.volume
        muted: root.runtime.audio.muted
        powerProfile: root.runtime.power.profile
    }
    
    Connections {
        function onVolumeChanged() {
            osd.osdType = "volume";
            osd.value = root.runtime.audio.volume;
            osd.muted = root.runtime.audio.muted;
            if (root.hasScreen) osd.showOSD();
        }
        
        target: root.runtime.audio
    }
    
    Connections {
        function onLevelChanged() {
            osd.osdType = "brightness";
            osd.value = root.runtime.brightness.percent / 100;
            osd.muted = false;
            if (root.hasScreen) osd.showOSD();
        }
        
        target: root.runtime.brightness
    }
    
    Connections {
        target: root.runtime.power
        
        function onProfileSwitched() {
            osd.osdType = "power";
            osd.powerProfile = root.runtime.power.profile;
            if (root.hasScreen) osd.showOSD();
        }
    }
    
    runtime: Shell {
        dashboardActive: root.hasScreen && dashboard.opened
        resourcesActive: root.hasScreen && dashboard.resourcesActive
        mediaActive: root.hasScreen && mediaCenter.opened
    }
    
    Component.onCompleted: {
        if (runtime.inhibit)
        runtime.inhibit.targetWindow = root
    }
    
    IpcHandler {
        target: "controlcenter"
        function open() { if (root.hasScreen) { root.controlPinned = true; controlCenter.opened = true } }
        function close() { root.controlPinned = false; controlCenter.opened = false }
        function toggle() {
            if (controlCenter.opened) close()
            else open()
        }
    }

    IpcHandler {
        target: "mediacenter"
        function open() { root.suppressMediaHover = false; root.mediaPinned = true }
        function close() {
            root.suppressMediaHover = root.mediaHoverActive
            root.mediaPinned = false
        }
        function toggle() {
            if (mediaCenter.opened) close()
            else open()
        }
    }

    IpcHandler {
        target: "settings"
        function get(): string { return root.runtime.settings.snapshot() }
        function reload(): string { return root.runtime.settings.reloadSettings() }
        function set(key: string, value: string): string {
            return root.runtime.settings.setValue(key, value)
        }
    }

    IpcHandler {
        target: "shell"

        // Point-in-time, read-only capability snapshot. No probing on demand.
        function capabilities(): string {
            const r = root.runtime
            return JSON.stringify({
                cpu: r.cpu.available, memory: r.memory.available, storage: r.storage.available,
                gpu: r.gpu.available, gpuUsage: r.gpu.usageAvailable, temperature: r.temperature.available,
                battery: r.battery.available, brightness: r.brightness.available, brightnessControl: r.brightness.canSet,
                audio: r.audio.available, bluetooth: r.bluetooth.available,
                network: r.network.available, wifi: r.network.wifiAvailable, wifiCanToggle: r.network.wifiCanToggle,
                networkSpeed: r.network.speedAvailable, media: r.media.available, power: r.power.available,
                uptime: r.uptime.available, notificationOwner: r.notifications.ownerState
            })
        }
        function resync(): string {
            return root.runtime.hyprland.resync() ? "accepted" : "unavailable"
        }
        function syncStatus(): string {
            return root.runtime.hyprland.syncStatus()
        }
        function volumeUp(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.setVolume(root.runtime.audio.volume + root.runtime.settings.volumeStep / 100)
            return "accepted"
        }
        function volumeDown(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.setVolume(root.runtime.audio.volume - root.runtime.settings.volumeStep / 100)
            return "accepted"
        }
        function volumeMute(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.toggleMute()
            return "accepted"
        }
        function brightnessUp(): string {
            if (!root.runtime.brightness.canSet) return "unavailable"
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent + root.runtime.settings.brightnessStep)
            return "accepted"
        }
        function brightnessDown(): string {
            if (!root.runtime.brightness.canSet) return "unavailable"
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent - root.runtime.settings.brightnessStep)
            return "accepted"
        }
        function cyclePower(): string {
            const power = root.runtime.power
            const order = power.profiles
            if (!power.available || order.length === 0) return "unavailable"
            if (power.profileSetter.running || power.profileReader.running) return "busy"
            const idx = order.indexOf(power.profile)
            power.setProfile(order[(idx + 1) % order.length])
            return "accepted"
        }
        function mediaToggle(): string {
            if (!root.runtime.media.canToggle) return "unavailable"
            root.runtime.media.togglePlaying()
            return "accepted"
        }
        function mediaNext(): string {
            if (!root.runtime.media.canNext) return "unavailable"
            root.runtime.media.next()
            return "accepted"
        }
        function mediaPrevious(): string {
            if (!root.runtime.media.canPrevious) return "unavailable"
            root.runtime.media.previous()
            return "accepted"
        }
        function mediaStop(): string {
            return root.runtime.media.stopPlayback() ? "accepted" : "unavailable"
        }
        function clearNotifs(): string {
            const list = root.runtime?.notifications?.model?.values ?? []
            for (let i = list.length - 1; i >= 0; i--) {
                list[i].dismiss()
            }
            return "accepted"
        }
    }

}

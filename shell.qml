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
        controlPopup: controlCenter
        controlPinned: root.controlPinned
        onNotificationToggleRequested: notificationCenter.historyOpened = !notificationCenter.historyOpened
    }

    MediaCenter {
        id: mediaCenter
        
        mediaService: root.runtime.media
        
        opened: root.mediaPinned || (root.mediaHoverActive && !root.suppressMediaHover)
    }
    
    WallpaperSelector {
        id: wallpaperSelector
        wallpaperService: root.runtime.wallpaper
    }
    
    Dashboard {
        id: dashboard
        runtime: root.runtime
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
            osd.showOSD();
        }
        
        target: root.runtime.audio
    }
    
    Connections {
        function onLevelChanged() {
            osd.osdType = "brightness";
            osd.value = root.runtime.brightness.percent / 100;
            osd.muted = false;
            osd.showOSD();
        }
        
        target: root.runtime.brightness
    }
    
    Connections {
        target: root.runtime.power
        
        function onProfileSwitched() {
            osd.osdType = "power";
            osd.powerProfile = root.runtime.power.profile;
            osd.showOSD();
        }
    }
    
    runtime: Shell {
    }
    
    Component.onCompleted: {
        if (runtime.inhibit)
        runtime.inhibit.targetWindow = root
    }
    
    IpcHandler {
        target: "controlcenter"
        function open() { root.controlPinned = true; controlCenter.opened = true }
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
        target: "shell"

        function volumeUp(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.setVolume(root.runtime.audio.volume + 0.05)
            return "accepted"
        }
        function volumeDown(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.setVolume(root.runtime.audio.volume - 0.05)
            return "accepted"
        }
        function volumeMute(): string {
            if (!root.runtime.audio.available) return "unavailable"
            root.runtime.audio.toggleMute()
            return "accepted"
        }
        function brightnessUp(): string {
            if (!root.runtime.brightness.canSet) return "unavailable"
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent + 5)
            return "accepted"
        }
        function brightnessDown(): string {
            if (!root.runtime.brightness.canSet) return "unavailable"
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent - 5)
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

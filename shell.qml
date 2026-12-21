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
    }
    
    MediaCenter {
        id: mediaCenter
        
        mediaService: root.runtime.media
        
        opened: topBar.centerHovered || mediaCenter.hovered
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
        
        anchorWindow: root
        runtime: root.runtime
    }
    
    NotificationCenter{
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
        target: "shell"
        
        function volumeUp() {
            root.runtime.audio.setVolume(root.runtime.audio.volume + 0.05)
        }
        
        function volumeDown() {
            root.runtime.audio.setVolume(root.runtime.audio.volume - 0.05)
        }
        
        function volumeMute() {
            root.runtime.audio.toggleMute()
        }
        
        function brightnessUp() {
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent + 5)
        }
        
        function brightnessDown() {
            root.runtime.brightness.setBrightness(root.runtime.brightness.percent - 5)
        }
        
        function cyclePower() {
            const order = root.runtime.power.profiles
            if (!root.runtime.power.available || order.length === 0) return
            const idx = order.indexOf(root.runtime.power.profile)
            root.runtime.power.setProfile(order[(idx + 1) % order.length])
        }
        
        function mediaToggle() {
            root.runtime.media.togglePlaying()
        }
        
        function mediaNext() {
            root.runtime.media.next()
        }
        
        function mediaPrevious() {
            root.runtime.media.previous()
        }
        
        function clearNotifs() {
            const list = root.runtime?.notifications?.model?.values ?? []
            for (let i = list.length - 1; i >= 0; i--) {
                list[i].dismiss()
            }
        }
    }
    
}

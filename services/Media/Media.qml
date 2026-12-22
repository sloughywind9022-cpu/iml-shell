
import QtQuick
import Quickshell.Services.Mpris

QtObject {
    id: service

    property bool foreground: false
    onForegroundChanged: {
        if (foreground && activePlayer && activePlayer.positionSupported)
            activePlayer.positionChanged()
    }
    
    // Connected MPRIS players
    readonly property var players:
    Mpris.players.values
    
    readonly property int playerCount:
    players.length
    
    // Prefer the currently playing player.
    // If none is playing, use the first available player.
    readonly property var activePlayer: {
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying)
            return players[i]
        }
        
        return players.length > 0 ? players[0] : null
    }
    
    readonly property bool available:
    activePlayer !== null
    
    // Player information
    readonly property string playerName:
    activePlayer?.identity ?? ""
    
    readonly property string title:
    activePlayer?.trackTitle ?? ""
    
    readonly property string artist:
    activePlayer?.trackArtist ?? ""
    
    readonly property string album:
    activePlayer?.trackAlbum ?? ""
    
    readonly property string albumArt:
    activePlayer?.trackArtUrl ?? ""
    
    // Playback state
    readonly property bool playing:
    activePlayer?.isPlaying ?? false
    
    readonly property bool canToggle:
    activePlayer?.canTogglePlaying ?? false
    
    readonly property bool canNext:
    activePlayer?.canGoNext ?? false
    
    readonly property bool canPrevious:
    activePlayer?.canGoPrevious ?? false
    
    readonly property string status: {
        if (!available)
        return "No media player"
        
        if (playing)
        return "Playing"
        
        return "Paused"
    }
    
    
    readonly property real position:
    activePlayer?.position ?? 0
    
    readonly property real length:
    activePlayer?.length ?? 0
    
    readonly property bool lengthSupported:
    activePlayer?.lengthSupported ?? false
    
    readonly property bool canSeek:
    activePlayer?.canSeek ?? false
    
    function formatTime(seconds) {
        const total = Math.max(0, Math.floor(seconds))
        const minutes = Math.floor(total / 60)
        const remaining = total % 60
        
        return minutes + ":" + String(remaining).padStart(2, "0")
    }
    
    property Timer positionTimer: Timer {
        interval: 500
        repeat: true
        
        running: service.foreground && service.activePlayer !== null
        && service.activePlayer.isPlaying
        && service.activePlayer.positionSupported
        
        onTriggered: {
            if (service.activePlayer)
            service.activePlayer.positionChanged()
        }
    }
    
    // Playback controls
    function togglePlaying() {
        if (activePlayer && activePlayer.canTogglePlaying)
        activePlayer.togglePlaying()
    }
    
    function next() {
        if (activePlayer && activePlayer.canGoNext)
        activePlayer.next()
    }
    
    function previous() {
        if (activePlayer && activePlayer.canGoPrevious)
        activePlayer.previous()
    }
    
    function stopPlayback(): bool {
        if (!activePlayer || !activePlayer.canControl) return false
        activePlayer.stop()
        return true
    }

    function raisePlayer() {
        if (activePlayer && activePlayer.canRaise)
        activePlayer.raise()
    }
    
    property Connections playerConnections: Connections {
        target: Mpris.players
        
        function onObjectInsertedPost(player, index) {
            console.info(
            "[Media] Player connected:",
            player.identity,
            "| Index:",
            index
            )
            
            console.info(
            "[Media] Track:",
            player.trackTitle || "No track"
            )
        }
        
        function onObjectRemovedPost(player, index) {
            console.info(
            "[Media] Player disconnected at index:",
            index
            )
        }
    }
    
    Component.onCompleted: {
        console.log("[Media] Service initialized")
        console.log("[Media] Players:", playerCount)
    }
}

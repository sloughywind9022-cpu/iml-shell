// config/Theme.qml

pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // Base surfaces
    readonly property color background: "#15171b"
    readonly property color surface: "#202329"
    readonly property color surfaceElevated: "#222630"
    readonly property color surfaceAlt: "#292d34"
    readonly property color surfaceHover: "#303541"
    readonly property color surfaceActive: "#363a46"
    
    // Brand / Primary Coral
    readonly property color coral: "#ff786f"
    readonly property color coralLight: "#ffaaa0"
    readonly property color coralDark: "#d94e58"
    readonly property color coralSubtle: "#3b282b"
    
    // Text
    readonly property color foreground: "#eeeeee"
    readonly property color foregroundMuted: "#c5c9d4"
    readonly property color muted: "#9298a4"
    readonly property color subtle: "#777e90"
    readonly property color textOnAccent: "#17191f"
    
    // Borders & Overlays
    readonly property color border: "#35ffffff"
    readonly property color borderSubtle: "#3b404d"
    readonly property color backdrop: "#090b0f"
    
    // Semantic & Accents (Tiles, Sliders, Charts, Power)
    readonly property color accent: "#8ab4f8"
    readonly property color accentLight: "#a6c8ff"
    readonly property color accentDark: "#6da5ff"
    readonly property color accentSurface: "#263b50"
    
    readonly property color info: "#61ddff"
    readonly property color cyan: "#98fffa"
    readonly property color blue: "#3b82f6"
    readonly property color purple: "#a855f7"
    
    readonly property color success: "#8bd5a1"
    readonly property color successSurface: "#263b35"
    readonly property color warning: "#f5a97f"
    readonly property color warningSurface: "#3b302b"
    readonly property color danger: "#ff6b6b"

    // M3.1 shared dimensional tokens; existing palette remains authoritative.
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 12
    readonly property int spaceLg: 16
    readonly property int iconSmall: 18
    readonly property int iconMedium: 24
    readonly property int iconLarge: 32
    readonly property int powerButtonHeight: 44
    readonly property int radiusMd: 12
    readonly property int motionFast: 150
}

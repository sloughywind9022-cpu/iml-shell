.pragma library

var names = ["airplane-mode", "apply", "back", "battery", "battery-0", "battery-100", "battery-20", "battery-40", "battery-60", "battery-80", "battery-charging", "battery-low", "bell", "bluetooth", "bluetooth-connected", "bluetooth-off", "brightness", "calendar", "check", "clear", "clock", "close", "coffee-empty", "coffee-hot", "collapse", "cpu", "do-not-disturb", "ethernet", "expand", "favorite", "gallery", "gpu", "headphones", "info", "keyboard", "location", "lock", "logout", "menu", "microphone", "microphone-muted", "minus", "monitor", "network", "next", "night-light", "pause", "performance", "play", "plus", "power-saver", "previous", "ram", "refresh", "repeat", "restart", "search", "settings", "shuffle", "shutdown", "sleep", "storage", "temperature", "volume", "volume-low", "volume-mute", "warning", "wifi", "wifi-off"];

function resolve(name) {
    return names.indexOf(name) >= 0 ? name : "info";
}
function batteryIcon(available, percent, status) {
    if (!available || typeof percent !== "number" || !isFinite(percent)) return "info";
    if (status === "Charging") return "battery-charging";
    var level = Math.round(Math.max(0, Math.min(100, percent)) / 20) * 20;
    return "battery-" + level;
}
function audioIcon(available, muted, percent) {
    if (!available) return "info";
    if (muted || percent <= 0) return "volume-mute";
    return percent < 50 ? "volume-low" : "volume";
}
function networkIcon(ethernet, wifiEnabled, connected) {
    if (ethernet) return "ethernet";
    return wifiEnabled && connected ? "wifi" : "wifi-off";
}
function bluetoothIcon(available, enabled, connected) {
    if (!available || !enabled) return "bluetooth-off";
    return connected ? "bluetooth-connected" : "bluetooth";
}

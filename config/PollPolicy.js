.pragma library

// milliseconds; zero means no periodic poll (startup/foreground refresh remains).
function interval(kind, foreground) {
    switch (kind) {
        case "cpu": return foreground ? 1000 : 10000;
        case "memory": return foreground ? 1000 : 10000;
        case "gpu": return foreground ? 2000 : 0;
        case "temperature": return foreground ? 2000 : 30000;
        case "storage": return foreground ? 10000 : 60000;
        case "uptime": return foreground ? 1000 : 15000;
        case "network": return foreground ? 1000 : 5000;
        default: return 0;
    }
}
function resources(opened, compact, showResources) {
    return opened && (!compact || showResources);
}
function shouldRefresh(foreground, busy) {
    return foreground && !busy;
}

.pragma library

function names(monitors) {
    return Array.from(new Set((monitors ?? []).filter(m => m && typeof m.name === "string" && m.name !== "").map(m => m.name))).sort()
}
function connectedNames(monitors, screens) {
    const screenNames = names(screens)
    return names(monitors).filter(name => screenNames.includes(name))
}
function retainConnected(attempted, connected) {
    return (attempted ?? []).filter(name => connected.includes(name))
}
function selectScreen(screens, monitorNames, focusedName) {
    const available = (screens ?? []).filter(s => !!s && typeof s.name === "string" && s.name !== "")
    const known = available.filter(s => (monitorNames ?? []).includes(s.name))
    const focused = known.find(s => s.name === focusedName)
    if (focused) return focused
    const candidates = (known.length ? known : available).slice()
    candidates.sort((a,b) => a.name < b.name ? -1 : a.name > b.name ? 1 : 0)
    return candidates[0] ?? null
}
function monitorNameForScreen(screen, monitorNames) {
    return screen && (monitorNames ?? []).includes(screen.name) ? screen.name : ""
}
function activeMapping(workspaces, active, focusedName, monitorNames) {
    if (!active || !focusedName || !(monitorNames ?? []).includes(focusedName)) return null
    let found = false
    for (const w of workspaces ?? []) {
        if (!w) continue
        for (const t of w.toplevels?.values ?? []) {
            if (!t || !(t === active || t.wayland === active || t.handle === active)) continue
            found = true
            // A stale workspace membership must not send a title to the wrong output.
            if (!w.monitor?.name || (t.workspace && t.workspace.id !== w.id)) continue
            const monitor = t.monitor?.name ?? w.monitor.name
            const screens = active.screens ?? []
            if (!t.monitor?.name && screens.length > 0 && !screens.some(s => s?.name === monitor)) continue
            if (monitor !== w.monitor.name || monitor !== focusedName) continue
            return {toplevel:t, monitorName:monitor, workspaceId:w.id,
                title:t.title ?? active.title ?? "", address:t.address ?? "",
                appId:t.wayland?.appId ?? t.handle?.appId ?? active.appId ?? "", urgent:!!t.urgent}
        }
    }
    if (found) return null
    // QS may have the Wayland handle before its Hyprland mapping becomes available.
    if ((active.screens ?? []).some(s => s?.name === focusedName))
        return {toplevel:active, monitorName:focusedName, workspaceId:null,
            title:active.title ?? "", address:"", appId:active.appId ?? "", urgent:false}
    return null
}
function restoreCandidates(assignments, connected, attempted, contains) {
    return Object.keys(assignments ?? {}).sort().filter(name =>
        connected.includes(name) && !attempted.includes(name) &&
        typeof assignments[name] === "string" && assignments[name] !== "" && contains(assignments[name]))
        .map(name => ({monitor:name,path:assignments[name]}))
}

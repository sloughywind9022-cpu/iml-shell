.pragma library

// A read-only projection of Quickshell's live workspace model.
// Never derive IDs from display names, synthesize empty IDs, or cache QObjects.
function validId(id) {
    return Number.isSafeInteger(id) && id !== 0
}
function kind(id, name) {
    if (name === "special" || name.startsWith("special:"))
        return "special"
    return id > 0 ? "numeric" : "named"
}
function compare(a, b) {
    const rank = { numeric: 0, named: 1, special: 2 }
    const group = rank[a.kind] - rank[b.kind]
    if (group) return group
    if (a.kind === "numeric") return a.id - b.id
    if (a.name !== b.name) return a.name < b.name ? -1 : 1
    return a.id - b.id
}
function project(workspaces, focused, focusedMonitor) {
    const focusId = validId(focused?.id) ? focused.id : null
    const monitorName = focusedMonitor?.name ?? ""
    const records = []
    const seen = new Set()
    for (const w of workspaces ?? []) {
        if (!w || !validId(w.id) || seen.has(w.id)) continue
        seen.add(w.id)
        const name = w.name || String(w.id)
        const type = kind(w.id, name)
        const monitor = w.monitor?.name ?? ""
        const windows = w.toplevels?.values
        const count = windows == null ? null : windows.filter(t => !!t).length
        records.push({
            id: w.id, name: name, kind: type,
            label: type === "special" ? (name === "special" ? "S" : "S:" + name.slice(8)) : name,
            monitorName: monitor,
            onFocusedMonitor: monitor !== "" && monitor === monitorName,
            focused: focusId !== null && w.id === focusId,
            active: !!w.active,
            urgent: !!w.urgent,
            windowCount: count,
            occupied: count === null ? null : count > 0,
            canActivate: type !== "special" && monitorName !== "" && monitor !== ""
        })
    }
    return records.sort(compare)
}
function nextId(records, monitorName, activeId, delta) {
    if (!monitorName || !validId(activeId) || (delta !== -1 && delta !== 1))
        return null
    const local = records.filter(r => r.monitorName === monitorName && r.kind !== "special" && r.canActivate)
    if (local.length < 2) return null
    const current = local.findIndex(r => r.id === activeId)
    if (current < 0) return null
    return local[(current + delta + local.length) % local.length].id
}
function activateExisting(workspaces, id, focusedMonitor) {
    if (!validId(id) || !focusedMonitor?.name) return false
    const w = (workspaces ?? []).find(item => item && item.id === id)
    if (!w || !w.monitor?.name || kind(w.id, w.name || String(w.id)) === "special"
        || typeof w.activate !== "function") return false
    w.activate()
    return true // Request submitted, not compositor-confirmed.
}

// A stable ID model keeps delegates alive when only status changes.
function orderedIds(records, previous) {
    const ids = records.map(r => r.id)
    if (previous && previous.length === ids.length && ids.every((id, i) => id === previous[i]))
        return previous
    return ids
}

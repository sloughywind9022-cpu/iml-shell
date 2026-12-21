.pragma library

var MONITORS = 1
var WORKSPACES = 2
var WINDOWS = 4
var ALL = MONITORS | WORKSPACES | WINDOWS

// Quickshell already updates ordinary focus/title/activation events.
// Only topology and structural changes receive a coalesced reconciliation.
function eventMask(name) {
    switch (name) {
    case "monitoradded": case "monitoraddedv2":
    case "monitorremoved": case "monitorremovedv2":
    case "configreloaded":
    case "moveworkspace": case "moveworkspacev2":
    case "activespecial": case "activespecialv2":
        return ALL
    case "createworkspace": case "createworkspacev2":
    case "destroyworkspace": case "destroyworkspacev2":
    case "renameworkspace":
        return MONITORS | WORKSPACES
    case "movewindow": case "movewindowv2":
        return WORKSPACES | WINDOWS
    default:
        return 0
    }
}
function validMask(mask) {
    return Number.isInteger(mask) && mask > 0 && mask <= ALL
}
function merge(previous, incoming) {
    return (validMask(previous) ? previous : 0) | (validMask(incoming) ? incoming : 0)
}
function execute(mask, api) {
    let submittedMask = 0
    const errors = []
    if (!validMask(mask)) return {submittedMask: submittedMask, errors: errors}
    function run(bit, name, action) {
        if (!(mask & bit)) return
        try {
            action()
            submittedMask |= bit
        } catch (_) {
            errors.push(name)
        }
    }
    run(MONITORS, "monitors", () => api.refreshMonitors())
    run(WORKSPACES, "workspaces", () => api.refreshWorkspaces())
    run(WINDOWS, "toplevels", () => api.refreshToplevels())
    return {submittedMask: submittedMask, errors: errors}
}

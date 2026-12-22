.pragma library

function validIndex(index, count) {
    return Number.isInteger(index) && Number.isInteger(count) && index >= 0 && index < count;
}

function move(index, count, columns, direction) {
    if (!Number.isInteger(count) || count <= 0) return -1;
    columns = Number.isInteger(columns) && columns > 0 ? columns : 1;
    if (!validIndex(index, count)) return direction === "end" ? count - 1 : 0;
    switch (direction) {
        case "left": return Math.max(0, index - 1);
        case "right": return Math.min(count - 1, index + 1);
        case "up": return index < columns ? index : index - columns;
        case "down": return index + columns < count ? index + columns : (Math.floor(index / columns) < Math.floor((count - 1) / columns) ? count - 1 : index);
        case "home": return 0;
        case "end": return count - 1;
        default: return index;
    }
}

function knownAction(action) {
    return action === "logout" || action === "suspend" || destructive(action);
}

function destructive(action) {
    return action === "reboot" || action === "poweroff";
}

function canRequest(action, opened, busy, pending) {
    return opened && !busy && pending === "" && knownAction(action);
}

function canConfirm(action, opened, busy) {
    return opened && !busy && destructive(action);
}

function shouldClose(pinned, islandHovered, popupHovered) {
    return !pinned && !islandHovered && !popupHovered;
}

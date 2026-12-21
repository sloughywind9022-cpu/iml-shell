.pragma library

function counterSample(previous, timestamp, raw, now) {
    const text = typeof raw === "string" ? raw.trim() : "";
    const value = /^\d+$/.test(text) ? Number(text) : NaN;
    if (!Number.isSafeInteger(value) || value < 0 || !Number.isFinite(now))
        return {previous: -1, timestamp: 0, speed: 0, available: false};
    const elapsed = (now - timestamp) / 1000;
    const valid = previous >= 0 && value >= previous && elapsed > 0;
    return {previous: value, timestamp: now,
        speed: valid ? (value - previous) / elapsed / 1000000 : 0, available: valid};
}

function notificationOwner(raw, ownPid) {
    const match = typeof raw === "string" ? raw.trim().match(/^u\s+(\d+)$/) : null;
    if (!match || !Number.isSafeInteger(Number(match[1])) || Number(match[1]) <= 0
        || !Number.isSafeInteger(ownPid) || ownPid <= 0)
        return "unknown";
    return Number(match[1]) === ownPid ? "iml" : "external";
}

function preferredWifi(devices) {
    return devices.find(d => (d.networks?.values ?? []).some(n => n && n.connected))
        ?? devices[0] ?? null;
}

function preferredWired(devices) {
    return devices.find(d => d.connected) ?? devices[0] ?? null;
}

function uniqueNetworks(networks) {
    const map = new Map();
    for (const net of networks) {
        if (!net || !net.name) continue;
        const old = map.get(net.name);
        if (!old || (net.connected && !old.connected)
            || (!!net.connected === !!old.connected && net.signalStrength > old.signalStrength))
            map.set(net.name, net);
    }
    return Array.from(map.values()).sort((a,b) => Number(!!b.connected) - Number(!!a.connected)
        || b.signalStrength - a.signalStrength);
}

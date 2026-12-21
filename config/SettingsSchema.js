.pragma library

var VERSION = 1;

function defaults() {
    return {schemaVersion: VERSION, controls: {volumeStep: 5, brightnessStep: 5},
        behavior: {hoverCloseDelayMs: 250}};
}

function object(value) {
    return value !== null && typeof value === "object" && !Array.isArray(value);
}

function known(value, keys) {
    return Object.keys(value).every(k => keys.includes(k));
}

function integer(value, min, max) {
    return Number.isInteger(value) && value >= min && value <= max;
}

function normalize(raw) {
    if (!object(raw)) return {ok: false, error: "Expected a JSON object"};
    const version = raw.schemaVersion === undefined ? 0 : raw.schemaVersion;
    if (version !== 0 && version !== VERSION)
        return {ok: false, error: "Unsupported schemaVersion: " + version};

    let source = raw;
    if (version === 0) {
        if (!known(raw, ["schemaVersion", "volumeStep", "brightnessStep", "hoverCloseDelayMs"]))
            return {ok: false, error: "Unknown legacy setting"};
        source = {schemaVersion: VERSION, controls: {}, behavior: {}};
        for (const key of ["volumeStep", "brightnessStep"])
            if (raw[key] !== undefined) source.controls[key] = raw[key];
        if (raw.hoverCloseDelayMs !== undefined)
            source.behavior.hoverCloseDelayMs = raw.hoverCloseDelayMs;
    }
    if (!known(source, ["schemaVersion", "controls", "behavior"]))
        return {ok: false, error: "Unknown setting group"};
    const controls = source.controls === undefined ? {} : source.controls;
    const behavior = source.behavior === undefined ? {} : source.behavior;
    if (!object(controls) || !known(controls, ["volumeStep", "brightnessStep"])
        || !object(behavior) || !known(behavior, ["hoverCloseDelayMs"]))
        return {ok: false, error: "Invalid group or unknown setting"};

    const result = defaults();
    for (const key of ["volumeStep", "brightnessStep"]) {
        if (controls[key] === undefined) continue;
        if (!integer(controls[key], 1, 25)) return {ok: false, error: "Invalid controls." + key};
        result.controls[key] = controls[key];
    }
    if (behavior.hoverCloseDelayMs !== undefined) {
        if (!integer(behavior.hoverCloseDelayMs, 0, 2000))
            return {ok: false, error: "Invalid behavior.hoverCloseDelayMs"};
        result.behavior.hoverCloseDelayMs = behavior.hoverCloseDelayMs;
    }
    return {ok: true, migrated: version === 0, value: result};
}

function parse(text) {
    try { return normalize(JSON.parse(text)); }
    catch (_) { return {ok: false, error: "Invalid JSON"}; }
}

function update(current, key, valueText) {
    const allowed = ["controls.volumeStep", "controls.brightnessStep", "behavior.hoverCloseDelayMs"];
    if (!allowed.includes(key)) return {ok: false, error: "Unknown setting: " + key};
    let value;
    try { value = JSON.parse(valueText); }
    catch (_) { return {ok: false, error: "Expected JSON integer"}; }
    const copy = JSON.parse(JSON.stringify(current));
    const parts = key.split(".");
    copy[parts[0]][parts[1]] = value;
    return normalize(copy);
}

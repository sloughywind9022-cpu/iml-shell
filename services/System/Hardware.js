.pragma library

// Probe output uses tabs; an empty field means unavailable, never zero.
function number(value) {
    if (value === null || value === undefined || String(value).trim() === "")
        return null;
    const n = Number(value);
    return Number.isFinite(n) ? n : null;
}

function nonnegative(value) {
    const n = number(value);
    return n !== null && n >= 0 ? n : null;
}

function parseBacklight(data, preferred) {
    const rows = data.split("\n").map(line => line.split("\t"));
    const setter = rows.some(row => row[0] === "setter" && row[1] === "1");
    const devices = rows.filter(row => row[0] === "backlight").map(row => ({
        name: row[1], type: row[2], current: nonnegative(row[3]), maximum: nonnegative(row[4])
    })).filter(d => d.name && d.current !== null && d.maximum > 0 && d.current <= d.maximum);
    const ranks = {raw: 0, platform: 1, firmware: 2};
    devices.sort((a, b) => (ranks[a.type] ?? 3) - (ranks[b.type] ?? 3) || a.name.localeCompare(b.name));
    const device = devices.find(d => d.name === preferred) || devices[0];
    return device ? {name: device.name, current: device.current, maximum: device.maximum, canSet: setter} : null;
}

function parseGpu(data) {
    const devices = [];
    for (const line of data.split("\n")) {
        if (line.startsWith("nvidia\t")) {
            const p = line.slice(7).split(",").map(v => v.trim());
            if (p.length !== 7 || !p[0]) continue;
            devices.push({name: p[0], backend: "nvidia-smi", usage: nonnegative(p[1]),
                memoryUsed: nonnegative(p[2]), memoryTotal: nonnegative(p[3]),
                temperature: number(p[4]), power: nonnegative(p[5]), powerLimit: nonnegative(p[6])});
        } else if (line.startsWith("drm\t")) {
            const p = line.split("\t");
            if (!p[1] || !p[2]) continue;
            const brands = {"0x1002": "AMD", "0x8086": "Intel", "0x10de": "NVIDIA", "0x13b5": "ARM", "0x5143": "Qualcomm"};
            const scaled = (v, scale) => { const n = nonnegative(v); return n === null ? null : n / scale; };
            devices.push({name: (brands[p[2]] || "GPU") + " (" + p[1] + ")", backend: "drm",
                usage: nonnegative(p[3]), memoryUsed: scaled(p[4], 1048576),
                memoryTotal: scaled(p[5], 1048576), temperature: scaled(p[6], 1000),
                power: scaled(p[7], 1000000), powerLimit: scaled(p[8], 1000000)});
        }
    }
    for (const d of devices) {
        if (d.usage !== null && d.usage > 100) d.usage = null;
        if (d.memoryTotal === 0 || (d.memoryUsed !== null && d.memoryTotal !== null && d.memoryUsed > d.memoryTotal)) {
            d.memoryUsed = null; d.memoryTotal = null;
        }
    }
    return devices.find(d => d.backend === "nvidia-smi" && d.usage !== null)
        || devices.find(d => d.usage !== null) || devices.find(d => d.backend === "nvidia-smi")
        || devices[0] || null;
}

function parseTemperature(data) {
    const split = data.indexOf("\n--thermal--\n");
    const json = split < 0 ? data : data.slice(0, split);
    const thermal = split < 0 ? "" : data.slice(split + 13);
    const packages = [], cores = [], fallback = [];
    function value(feature) {
        if (!feature || typeof feature !== "object") return null;
        const key = Object.keys(feature).find(k => /^temp\d+_input$/.test(k));
        return key ? temperature(feature[key]) : null;
    }
    function temperature(v) {
        const n = number(v);
        return n !== null && n >= -40 && n <= 150 ? n : null;
    }
    try {
        const chips = JSON.parse(json);
        for (const chip of Object.keys(chips)) {
            if (!/^(coretemp|k10temp|zenpower|cpu_thermal|cpu-thermal|soc_thermal)/i.test(chip)) continue;
            const features = chips[chip];
            if (!features || typeof features !== "object") continue;
            const hasDie = value(features.Tdie) !== null;
            for (const label of Object.keys(features)) {
                const n = value(features[label]);
                if (n === null) continue;
                if (/^Core \d+$/i.test(label)) cores.push(n);
                else if (/^Package id \d+$/i.test(label) || /^Tdie$/i.test(label)
                    || (!hasDie && /^Tctl$/i.test(label))) packages.push(n);
                else if (/^(Tccd\d+|temp\d+|CPU)$/i.test(label)) fallback.push(n);
            }
        }
    } catch (_) { /* sysfs fallback remains usable when sensors is absent or invalid */ }
    for (const line of thermal.split("\n")) {
        const n = number(line);
        const t = n === null ? null : temperature(n / 1000);
        if (t !== null) fallback.push(t);
    }
    const values = packages.length ? packages : (cores.length ? cores : fallback);
    return values.length ? {cpu: Math.max(...values), cores: cores} : null;
}

function parseFrequency(data) {
    const values = data.split(/\s+/).map(nonnegative).filter(n => n !== null && n > 0);
    return values.length ? values.reduce((a, b) => a + b, 0) / values.length / 1000 : null;
}

// Only constant shell code is executed. Device names passed to setters are argv, not shell code.
var backlightProbe = [
    'if command -v brightnessctl >/dev/null 2>&1; then printf "setter\\t1\\n"; fi',
    'for d in /sys/class/backlight/*; do',
    '  [ -r "$d/brightness" ] && [ -r "$d/max_brightness" ] || continue',
    '  printf "backlight\\t%s\\t%s\\t%s\\t%s\\n" "${d##*/}" "$(cat "$d/type" 2>/dev/null)" "$(cat "$d/brightness" 2>/dev/null)" "$(cat "$d/max_brightness" 2>/dev/null)"',
    'done'
].join("\n");

var gpuProbe = [
    'if command -v nvidia-smi >/dev/null 2>&1; then',
    '  if command -v timeout >/dev/null 2>&1; then runner="timeout 3"; else runner=""; fi',
    '  LC_ALL=C $runner nvidia-smi --query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw,power.limit --format=csv,noheader,nounits 2>/dev/null | while IFS= read -r line; do printf "nvidia\\t%s\\n" "$line"; done',
    'fi',
    'readval() { cat "$1" 2>/dev/null; }',
    'for card in /sys/class/drm/card[0-9]*; do',
    '  case "${card##*/}" in *-*) continue;; esac',
    '  d="$card/device"; [ -d "$d" ] || continue',
    '  vendor=$(readval "$d/vendor"); [ -n "$vendor" ] || vendor=unknown',
    '  temp=""; power=""; limit=""',
    '  for h in "$d"/hwmon/hwmon*; do',
    '    [ -d "$h" ] || continue',
    '    [ -n "$temp" ] || temp=$(readval "$h/temp1_input")',
    '    [ -n "$power" ] || power=$(readval "$h/power1_average")',
    '    [ -n "$power" ] || power=$(readval "$h/power1_input")',
    '    [ -n "$limit" ] || limit=$(readval "$h/power1_cap")',
    '  done',
    '  printf "drm\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n" "${card##*/}" "$vendor" "$(readval "$d/gpu_busy_percent")" "$(readval "$d/mem_info_vram_used")" "$(readval "$d/mem_info_vram_total")" "$temp" "$power" "$limit"',
    'done'
].join("\n");

var temperatureProbe = [
    'if command -v sensors >/dev/null 2>&1; then LC_ALL=C sensors -j 2>/dev/null; fi',
    'printf "\\n--thermal--\\n"',
    'for d in /sys/class/thermal/thermal_zone*; do',
    '  case "$(cat "$d/type" 2>/dev/null)" in x86_pkg_temp|cpu-thermal|cpu_thermal|cpu[0-9]*-thermal|soc_thermal) cat "$d/temp" 2>/dev/null;; esac',
    'done'
].join("\n");

var frequencyProbe = [
    'found=0',
    'set -- /sys/devices/system/cpu/cpufreq/policy*',
    'if [ ! -d "$1" ]; then set -- /sys/devices/system/cpu/cpu[0-9]*/cpufreq; fi',
    'for d in "$@"; do',
    '  for f in scaling_cur_freq cpuinfo_cur_freq cpuinfo_avg_freq; do',
    '    v=$(cat "$d/$f" 2>/dev/null) || continue',
    '    case "$v" in ""|0|*[!0-9]*) continue;; esac',
    '    printf "%s\\n" "$v"; found=1; break',
    '  done',
    'done',
    'if [ "$found" = 0 ]; then LC_ALL=C awk -F: \'/^cpu MHz[[:space:]]*:/ {if ($2+0>0) print $2*1000}\' /proc/cpuinfo; fi'
].join("\n");

function parsePowerProfiles(data) {
    const profiles = [];
    let active = "";
    for (const line of data.split("\n")) {
        const match = line.match(/^\s*(\*\s*)?(power-saver|balanced|performance):\s*$/);
        if (!match) continue;
        if (!profiles.includes(match[2])) profiles.push(match[2]);
        if (match[1]) active = match[2];
    }
    return {profiles: ["power-saver", "balanced", "performance"].filter(p => profiles.includes(p)), active: active};
}

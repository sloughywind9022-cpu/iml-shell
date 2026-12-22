.pragma library

function parseKernel(text) {
    if (typeof text !== "string") return "";
    var value = text.trim();
    // uname -r returns one nonempty kernel release token.
    return /^[^\s\x00-\x1f\x7f]+$/.test(value) ? value : "";
}
function releaseValue(raw) {
    var v = raw.trim();
    if (!v) return "";
    var quote = v.charAt(0);
    if (quote === '"' || quote === "'") {
        if (v.length < 2 || v.charAt(v.length - 1) !== quote) return "";
        v = v.slice(1, -1);
        if (quote === '"') v = v.replace(/\\(["\\$`])/g, "$1");
    } else {
        v = v.replace(/\\(["'\\$` ])/g, "$1");
    }
    return v.replace(/[\x00-\x1f\x7f]/g, "").trim();
}
function parseDistro(text) {
    if (typeof text !== "string") return "";
    var values = Object.create(null);
    var lines = text.split(/\r?\n/);
    for (var i = 0; i < lines.length; i++) {
        var m = lines[i].match(/^\s*(PRETTY_NAME|NAME|ID)\s*=\s*(.*)$/);
        if (m) values[m[1]] = releaseValue(m[2]);
    }
    return values.PRETTY_NAME || values.NAME || values.ID || "";
}

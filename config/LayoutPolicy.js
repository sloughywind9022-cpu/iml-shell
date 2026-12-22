.pragma library

function dimension(n) {
    return typeof n === "number" && isFinite(n) ? Math.max(0, Math.floor(n)) : 0;
}
function dashboard(w, h) {
    w = dimension(w); h = dimension(h);
    var horizontal = w >= 1000 ? 96 : 24;
    var vertical = h >= 600 ? 116 : 24;
    var width = Math.min(1260, Math.max(0, w - horizontal));
    var height = Math.min(780, Math.max(0, h - vertical));
    return { width: width, height: height, compact: width < 900 || height < 440,
             offset: Math.min(18, Math.max(0, (h - height) / 2 - 8)) };
}
function control(w, h, bar) {
    w = dimension(w); h = dimension(h); bar = dimension(bar);
    var availableWidth = Math.max(0, w - 24);
    var panelWidth = Math.min(450, availableWidth);
    var panelHeight = Math.min(600, Math.max(0, h - bar - 12));
    var side = availableWidth >= 450 + 320 + 10 && panelHeight >= 300;
    return { panelWidth: panelWidth, panelHeight: panelHeight, side: side,
             popupWidth: side ? 320 : panelWidth,
             popupTop: side ? Math.min(80, Math.max(0, panelHeight - 240)) : 0 };
}
function wallpaper(w, h) {
    w = dimension(w); h = dimension(h);
    var top = Math.min(72, Math.max(0, h - 300));
    var width = Math.min(760, Math.max(0, w - 24));
    var height = Math.min(540, Math.max(0, h - top - 8));
    return { width: width, height: height, top: top, windowHeight: top + height };
}
function columns(width, target, maxColumns) {
    return Math.max(1, Math.min(maxColumns, Math.floor(dimension(width) / Math.max(1, target))));
}

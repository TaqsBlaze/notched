.pragma library

function percent(value, maximum) {
    return maximum > 0 ? Math.round(100 * value / maximum) : 0;
}
function clamp(value, minimum, maximum) {
    return Math.max(minimum, Math.min(maximum, Number.isFinite(value) ? value : minimum));
}
function rawVolume(value, normalVolume) {
    return Math.round(clamp(value, 0, 100) / 100 * normalVolume);
}

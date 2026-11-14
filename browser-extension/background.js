const entries = new Map();
let port;
let reconnectTimer;
let retryDelay = 1000;

function linkedIn(url) {
    try {
        const parsed = new URL(url);
        return parsed.protocol === "https:" && ["linkedin.com", "www.linkedin.com"].includes(parsed.hostname);
    } catch { return false; }
}

function connect() {
    if (port) return;
    const connection = browser.runtime.connectNative("org.kde.notched.browser");
    port = connection;
    connection.onMessage.addListener(async message => {
        if (message.type === "ready") {
            retryDelay = 1000;
            for (const id of entries.keys()) await surface(id);
        }
        if (message.type !== "activate" || !Number.isInteger(message.tabId)) return;
        try {
            const tab = await browser.tabs.get(message.tabId);
            if (!linkedIn(tab.url)) throw new Error("The source tab is no longer a LinkedIn page");
            await browser.tabs.update(tab.id, {active: true});
            // KWin needs to restore the native window on some Firefox/Wayland
            // versions even after windows.update({focused: true}) succeeds.
            send({type: "focus", tabId: tab.id, title: tab.title || ""});
            await browser.windows.update(tab.windowId, {focused: true});
        } catch (error) {
            console.warn("Notched: could not restore the source tab", error);
            send({type: "error", message: String(error)});
        }
    });
    connection.onDisconnect.addListener(() => {
        if (port !== connection) return;
        port = null;
        for (const entry of entries.values()) entry.forwarded = 0;
        clearTimeout(reconnectTimer);
        reconnectTimer = setTimeout(connect, retryDelay);
        retryDelay = Math.min(30000, retryDelay * 2);
    });
}

function send(message) {
    if (!port) { connect(); return false; }
    try { port.postMessage(message); return true; }
    catch { return false; }
}

async function surface(tabId) {
    const entry = entries.get(tabId);
    if (!entry) return;
    try {
        const tab = await browser.tabs.get(tabId);
        if (!linkedIn(tab.url)) { remove(tabId); return; }
        const window = await browser.windows.get(tab.windowId);
        if (entries.get(tabId) !== entry) return;
        if (entry.count === 0 || (tab.active && window.focused && window.state !== "minimized")) {
            send({type: "clear", tabId});
            entry.forwarded = 0;
        } else if (entry.count !== entry.forwarded) {
            if (send({type: "badge", tabId, count: entry.count})) entry.forwarded = entry.count;
        }
    } catch { remove(tabId); }
}

function remove(tabId) {
    if (entries.delete(tabId)) send({type: "clear", tabId});
}

browser.runtime.onMessage.addListener((message, sender) => {
    if (message.type !== "badge" || !sender.tab || sender.frameId !== 0 || !linkedIn(sender.url)
            || !Number.isInteger(message.count) || message.count < 0 || message.count > 9999) return;
    const previous = entries.get(sender.tab.id);
    entries.set(sender.tab.id, {count: message.count, forwarded: previous?.forwarded || 0});
    return surface(sender.tab.id);
});
browser.tabs.onRemoved.addListener(remove);
browser.tabs.onUpdated.addListener((id, change) => {
    if (change.url && !linkedIn(change.url)) remove(id);
});
browser.tabs.onActivated.addListener(() => {
    for (const id of entries.keys()) surface(id);
});
browser.windows.onFocusChanged.addListener(() => {
    for (const id of entries.keys()) surface(id);
});

async function attach() {
    for (const tab of await browser.tabs.query({url: ["https://www.linkedin.com/*", "https://linkedin.com/*"]})) {
        try {
            await browser.tabs.executeScript(tab.id, {file: "badges.js"});
            await browser.tabs.executeScript(tab.id, {file: "content.js"});
        } catch (error) { console.warn("Notched: could not attach to LinkedIn", error); }
    }
}
browser.runtime.onInstalled.addListener(attach);
connect();
attach();

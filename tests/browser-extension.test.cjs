const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const fs = require('node:fs');
const path = require('node:path');
const source = file => fs.readFileSync(path.join(__dirname, '../browser-extension', file), 'utf8');

test('LinkedIn badge counts handle titles, duplicate navigation and 99+ badges', () => {
    const context = vm.createContext({});
    vm.runInContext(source('badges.js'), context);
    const badges = context.NotchedBadges;
    assert.equal(badges.titleCount('(12) LinkedIn'), 12);
    assert.equal(badges.titleCount('LinkedIn - 2026'), 0);
    assert.equal(badges.count('99+'), 99);
    assert.equal(badges.count('1,234'), 1234);
    const document = {title: '(3) LinkedIn', querySelectorAll: selector => [
        {querySelectorAll: () => [{textContent: selector.includes('notifications') ? '3' : '2'}]},
        {querySelectorAll: () => [{textContent: selector.includes('notifications') ? '3' : '2'}]}
    ]};
    assert.equal(badges.read(document), 5);
});

function harness() {
    const handlers = {}, sent = [], updates = [];
    const listen = name => ({addListener: fn => {handlers[name] = fn;}});
    let tab = {id: 42, windowId: 8, active: true, title: 'Feed | LinkedIn', url: 'https://www.linkedin.com/feed/'};
    let window = {id: 8, focused: false, state: 'minimized'};
    const port = {postMessage: message => sent.push(message), onMessage: listen('native'), onDisconnect: listen('disconnect')};
    const browser = {
        runtime: {connectNative: () => port, onMessage: listen('badge'), onInstalled: listen('installed')},
        tabs: {get: async () => tab, query: async () => [], executeScript: async () => {},
            update: async (id, change) => {updates.push(['tab', id, change]); return tab;},
            onRemoved: listen('removed'), onUpdated: listen('updated'), onActivated: listen('activated')},
        windows: {get: async () => window, update: async (id, change) => {updates.push(['window', id, change]);},
            onFocusChanged: listen('focus')}
    };
    const context = vm.createContext({browser, URL, console, setTimeout, clearTimeout});
    vm.runInContext(source('background.js'), context);
    return {handlers, sent, updates, tab, window,
        badge: count => handlers.badge({type: 'badge', count}, {tab, frameId: 0, url: tab.url})};
}

test('minimized LinkedIn tab notifies once, clicking restores the exact tab and window', async () => {
    const h = harness();
    await h.badge(3);
    await h.badge(3);
    assert.equal(h.sent.filter(m => m.type === 'badge').length, 1);
    await h.handlers.native({type: 'activate', tabId: 42});
    assert.equal(JSON.stringify(h.updates), JSON.stringify([
        ['tab', 42, {active: true}], ['window', 8, {focused: true}]
    ]));
    await h.badge(0);
    assert.equal(h.sent.at(-1).type, 'clear');
});

test('foreground tab is suppressed and unrelated pages or frames cannot publish', async () => {
    const h = harness();
    h.window.focused = true;
    h.window.state = 'normal';
    await h.badge(2);
    assert.equal(h.sent.some(m => m.type === 'badge'), false);
    await h.handlers.badge({type: 'badge', count: 3}, {tab: h.tab, frameId: 0, url: 'https://linkedin.com.example.org/'});
    await h.handlers.badge({type: 'badge', count: 3}, {tab: h.tab, frameId: 1, url: h.tab.url});
    assert.equal(h.sent.some(m => m.type === 'badge'), false);
    h.tab.url = 'https://example.org/';
    await h.handlers.native({type: 'activate', tabId: 42});
    assert.equal(h.updates.length, 0);
});

test('activation requests native focus even when the compositor reports a stale normal state', async () => {
    const h = harness();
    h.window.state = 'normal';
    await h.handlers.native({type: 'activate', tabId: 42});
    assert.equal(JSON.stringify(h.updates.at(-1)), JSON.stringify(['window', 8, {focused: true}]));
    assert.equal(JSON.stringify(h.sent.at(-1)), JSON.stringify({type: 'focus', tabId: 42, title: 'Feed | LinkedIn'}));
});

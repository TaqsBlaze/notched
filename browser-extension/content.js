(() => {
    if (globalThis.notchedBadgeObserver) return;
    let timer;
    let last = -1;
    function report() {
        const count = NotchedBadges.read(document);
        if (count === last) return;
        last = count;
        browser.runtime.sendMessage({type: "badge", count}).catch(() => {});
    }
    const schedule = () => {
        clearTimeout(timer);
        timer = setTimeout(report, 350);
    };
    globalThis.notchedBadgeObserver = new MutationObserver(schedule);
    globalThis.notchedBadgeObserver.observe(document.documentElement, {
        subtree: true, childList: true, characterData: true, attributes: true,
        attributeFilter: ["aria-label", "class", "data-test-notification-badge"]
    });
    document.addEventListener("visibilitychange", schedule);
    window.addEventListener("pageshow", schedule);
    report();
})();

/* The bridge reads counts only, never message bodies or account details. */
(() => {
    const count = text => {
        const match = String(text || "").trim().match(/^(\d[\d,]*)\+?$/);
        return match ? Math.min(9999, Number(match[1].replaceAll(",", ""))) : 0;
    };
    const titleCount = title => {
        const match = String(title || "").match(/^\s*\((\d[\d,]*)\+?\)/);
        return match ? count(match[1]) : 0;
    };
    function read(document) {
        let navCount = 0;
        // LinkedIn renders separate notification and messaging badges. Use the
        // largest copy of each badge (desktop/mobile nav may coexist).
        for (const section of ["notifications", "messaging"]) {
            let sectionCount = 0;
            for (const link of document.querySelectorAll(`nav a[href*="/${section}/"], #${section}-nav-item`)) {
                for (const badge of link.querySelectorAll(".notification-badge__count, .notification-badge__count-value, [data-test-notification-badge], .msg-overlay-bubble-header__unread-count")) {
                    sectionCount = Math.max(sectionCount, count(badge.textContent));
                }
            }
            navCount += sectionCount;
        }
        return Math.max(navCount, titleCount(document.title));
    }
    globalThis.NotchedBadges = {count, titleCount, read};
})();

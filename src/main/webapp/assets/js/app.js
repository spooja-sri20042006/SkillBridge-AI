/* SkillBridge AI — Shared Client Utilities (Vanilla JS) */
window.SkillBridge = (function () {
    function escapeHtml(value) {
        const div = document.createElement('div');
        div.textContent = value == null ? '' : String(value);
        return div.innerHTML;
    }

    async function api(url, options) {
        const res = await fetch(url, Object.assign({
            headers: { 'Content-Type': 'application/json' }
        }, options || {}));
        const text = await res.text();
        let data = {};
        try {
            data = text ? JSON.parse(text) : {};
        } catch (e) {
            data = { message: text };
        }
        if (!res.ok) {
            throw new Error(data.message || ('Request failed (' + res.status + ')'));
        }
        return data;
    }

    function showBanner(el, message, isError) {
        if (!el) return;
        el.className = 'sb-alert ' + (isError ? 'sb-alert-error' : '') + ' mb-3';
        el.textContent = message;
        el.classList.remove('d-none');
    }

    function dayLabel(dayNum) {
        const map = { 1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun' };
        return map[dayNum] || ('Day ' + dayNum);
    }

    return { escapeHtml, api, showBanner, dayLabel };
})();

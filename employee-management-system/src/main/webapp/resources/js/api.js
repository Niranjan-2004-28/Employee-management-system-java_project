/**
 * Shared frontend utilities: REST API client + small UI helpers.
 * Talks to the Spring REST controllers under /api/employees.
 */
// window.APP_CONTEXT_PATH is injected by each JSP page via
// <script>window.APP_CONTEXT_PATH = '${pageContext.request.contextPath}';</script>
const CTX = window.APP_CONTEXT_PATH || '';
const API_BASE = `${CTX}/api/employees`;

const Api = {
    async request(path, options = {}) {
        const res = await fetch(`${API_BASE}${path}`, {
            headers: { 'Content-Type': 'application/json' },
            ...options
        });
        const body = await res.json().catch(() => ({}));
        if (!res.ok) {
            throw new Error(body.message || `Request failed (${res.status})`);
        }
        return body;
    },
    getAll() { return this.request(''); },
    getById(id) { return this.request(`/${id}`); },
    create(data) { return this.request('', { method: 'POST', body: JSON.stringify(data) }); },
    update(id, data) { return this.request(`/${id}`, { method: 'PUT', body: JSON.stringify(data) }); },
    remove(id) { return this.request(`/${id}`, { method: 'DELETE' }); },
    search(keyword) { return this.request(`/search?keyword=${encodeURIComponent(keyword)}`); },
    byDepartment(dept) { return this.request(`/department/${encodeURIComponent(dept)}`); },
    departments() { return this.request('/departments'); },
    stats() { return this.request('/stats'); }
};

function showToast(message, type = 'success') {
    const existing = document.querySelector('.toast');
    if (existing) existing.remove();
    const toast = document.createElement('div');
    toast.className = `toast ${type === 'error' ? 'error' : ''}`;
    toast.textContent = message;
    document.body.appendChild(toast);
    setTimeout(() => toast.remove(), 3500);
}

function initials(first, last) {
    return `${(first || '').charAt(0)}${(last || '').charAt(0)}`.toUpperCase();
}

function formatCurrency(value) {
    if (value === null || value === undefined) return '-';
    return new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 }).format(value);
}

function formatDate(dateStr) {
    if (!dateStr) return '-';
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}

function escapeHtml(str) {
    const div = document.createElement('div');
    div.textContent = str ?? '';
    return div.innerHTML;
}

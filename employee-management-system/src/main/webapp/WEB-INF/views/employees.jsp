<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Employees · EmployeeHub" scope="request"/>
<%@ include file="_header.jsp" %>

<div class="page-head">
    <div>
        <p class="eyebrow">Directory</p>
        <h1 class="page-title">All Employees</h1>
        <p class="page-sub">Search, filter, and manage every employee record in the system.</p>
    </div>
    <a href="${pageContext.request.contextPath}/employees/add" class="btn btn-primary">+ Add Employee</a>
</div>

<div class="toolbar">
    <div class="search-box">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
        <input type="text" id="searchInput" placeholder="Search by name, email, or department…">
    </div>
    <select id="deptFilter" class="filter-select">
        <option value="">All departments</option>
    </select>
    <select id="statusFilter" class="filter-select">
        <option value="">All statuses</option>
        <option value="ACTIVE">Active</option>
        <option value="INACTIVE">Inactive</option>
        <option value="ON_LEAVE">On Leave</option>
        <option value="TERMINATED">Terminated</option>
    </select>
</div>

<div class="table-wrap">
    <table class="data-table">
        <thead>
        <tr>
            <th>ID</th>
            <th>Employee</th>
            <th>Department</th>
            <th>Designation</th>
            <th>Salary</th>
            <th>Joined</th>
            <th>Status</th>
            <th></th>
        </tr>
        </thead>
        <tbody id="empBody">
        <tr class="loading-row"><td colspan="8">Loading employees…</td></tr>
        </tbody>
    </table>
</div>

<!-- Delete confirmation modal -->
<div class="modal-overlay" id="deleteModal">
    <div class="modal-box">
        <h3>Delete employee?</h3>
        <p class="panel-sub" id="deleteModalText">This action can't be undone.</p>
        <div class="modal-actions">
            <button class="btn btn-secondary" id="cancelDelete">Cancel</button>
            <button class="btn btn-danger" id="confirmDelete">Delete</button>
        </div>
    </div>
</div>

<script>
let allEmployees = [];
let pendingDeleteId = null;

async function loadEmployees() {
    try {
        const res = await Api.getAll();
        allEmployees = res.data;
        populateDeptFilter(allEmployees);
        applyFilters();
    } catch (e) {
        showToast(e.message, 'error');
        document.getElementById('empBody').innerHTML =
            '<tr><td colspan="8" class="empty-state">Failed to load employees.</td></tr>';
    }
}

function populateDeptFilter(employees) {
    const select = document.getElementById('deptFilter');
    const depts = [...new Set(employees.map(e => e.department))].sort();
    select.innerHTML = '<option value="">All departments</option>' +
        depts.map(d => `<option value="${escapeHtml(d)}">${escapeHtml(d)}</option>`).join('');
}

function applyFilters() {
    const keyword = document.getElementById('searchInput').value.toLowerCase().trim();
    const dept = document.getElementById('deptFilter').value;
    const status = document.getElementById('statusFilter').value;

    let filtered = allEmployees.filter(e => {
        const matchesKeyword = !keyword ||
            `${e.firstName} ${e.lastName}`.toLowerCase().includes(keyword) ||
            e.email.toLowerCase().includes(keyword) ||
            e.department.toLowerCase().includes(keyword) ||
            e.designation.toLowerCase().includes(keyword);
        const matchesDept = !dept || e.department === dept;
        const matchesStatus = !status || e.status === status;
        return matchesKeyword && matchesDept && matchesStatus;
    });

    renderTable(filtered);
}

function renderTable(employees) {
    const tbody = document.getElementById('empBody');
    if (employees.length === 0) {
        tbody.innerHTML = `<tr><td colspan="8">
            <div class="empty-state">
                <h3>No employees found</h3>
                <p>Try adjusting your search or filters.</p>
            </div>
        </td></tr>`;
        return;
    }
    tbody.innerHTML = employees.map(e => `
        <tr>
            <td class="emp-id">#${e.id}</td>
            <td>
                <div class="name-cell">
                    <div class="avatar">${initials(e.firstName, e.lastName)}</div>
                    <div>
                        <div class="emp-name">${escapeHtml(e.firstName)} ${escapeHtml(e.lastName)}</div>
                        <div class="emp-email">${escapeHtml(e.email)}</div>
                    </div>
                </div>
            </td>
            <td>${escapeHtml(e.department)}</td>
            <td>${escapeHtml(e.designation)}</td>
            <td>${formatCurrency(e.salary)}</td>
            <td>${formatDate(e.dateOfJoining)}</td>
            <td><span class="badge badge-${e.status}">${e.status.replace('_',' ')}</span></td>
            <td>
                <div class="row-actions">
                    <a class="icon-btn" title="Edit" href="${window.APP_CONTEXT_PATH}/employees/edit?id=${e.id}">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                    </a>
                    <button class="icon-btn danger" title="Delete" onclick="askDelete(${e.id}, '${escapeHtml(e.firstName)} ${escapeHtml(e.lastName)}')">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 01-2 2H8a2 2 0 01-2-2L5 6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/></svg>
                    </button>
                </div>
            </td>
        </tr>
    `).join('');
}

function askDelete(id, name) {
    pendingDeleteId = id;
    document.getElementById('deleteModalText').textContent = `"${name}" will be permanently removed. This action can't be undone.`;
    document.getElementById('deleteModal').classList.add('open');
}

document.getElementById('cancelDelete').addEventListener('click', () => {
    document.getElementById('deleteModal').classList.remove('open');
    pendingDeleteId = null;
});

document.getElementById('confirmDelete').addEventListener('click', async () => {
    if (!pendingDeleteId) return;
    try {
        await Api.remove(pendingDeleteId);
        showToast('Employee deleted successfully');
        document.getElementById('deleteModal').classList.remove('open');
        await loadEmployees();
    } catch (e) {
        showToast(e.message, 'error');
    }
});

document.getElementById('searchInput').addEventListener('input', applyFilters);
document.getElementById('deptFilter').addEventListener('change', applyFilters);
document.getElementById('statusFilter').addEventListener('change', applyFilters);

loadEmployees();
</script>

<%@ include file="_footer.jsp" %>

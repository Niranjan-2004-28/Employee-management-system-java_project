<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Dashboard · EmployeeHub" scope="request"/>
<%@ include file="_header.jsp" %>

<div class="page-head">
    <div>
        <p class="eyebrow">Overview</p>
        <h1 class="page-title">Workforce Dashboard</h1>
        <p class="page-sub">Live snapshot of headcount, payroll, and department distribution — pulled straight from the database.</p>
    </div>
    <a href="${pageContext.request.contextPath}/employees/add" class="btn btn-primary">+ Add Employee</a>
</div>

<div class="stat-grid" id="statGrid">
    <div class="stat-card"><div class="stat-label">Total Employees</div><div class="stat-value">—</div></div>
    <div class="stat-card"><div class="stat-label">Active</div><div class="stat-value">—</div></div>
    <div class="stat-card"><div class="stat-label">On Leave</div><div class="stat-value">—</div></div>
    <div class="stat-card"><div class="stat-label">Monthly Payroll</div><div class="stat-value">—</div></div>
</div>

<div class="panel">
    <h3 class="panel-title">Department Distribution</h3>
    <p class="panel-sub">Headcount by department, computed live via a JPQL aggregate query.</p>
    <div id="deptDistribution">
        <div class="loading-row">Loading department data…</div>
    </div>
</div>

<div class="panel">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 4px;">
        <div>
            <h3 class="panel-title">Recently Added</h3>
            <p class="panel-sub">Latest employees in the system.</p>
        </div>
        <a href="${pageContext.request.contextPath}/employees" class="btn btn-secondary btn-sm">View all →</a>
    </div>
    <div class="table-wrap">
        <table class="data-table">
            <thead>
            <tr>
                <th>Employee</th>
                <th>Department</th>
                <th>Designation</th>
                <th>Status</th>
                <th>Joined</th>
            </tr>
            </thead>
            <tbody id="recentBody">
            <tr class="loading-row"><td colspan="5">Loading employees…</td></tr>
            </tbody>
        </table>
    </div>
</div>

<script>
(async function () {
    try {
        const [statsRes, empRes] = await Promise.all([Api.stats(), Api.getAll()]);
        renderStats(statsRes.data);
        renderDeptBars(statsRes.data.departmentDistribution, statsRes.data.totalEmployees);
        renderRecent(empRes.data);
    } catch (e) {
        showToast(e.message, 'error');
    }
})();

function renderStats(stats) {
    const grid = document.getElementById('statGrid');
    grid.innerHTML = `
        <div class="stat-card" style="--accent:#5B8DEF">
            <div class="stat-label">Total Employees</div>
            <div class="stat-value">${stats.totalEmployees}</div>
            <div class="stat-foot">across all departments</div>
        </div>
        <div class="stat-card" style="--accent:#3FBF7F">
            <div class="stat-label">Active</div>
            <div class="stat-value">${stats.activeEmployees}</div>
            <div class="stat-foot">currently working</div>
        </div>
        <div class="stat-card" style="--accent:#F5A623">
            <div class="stat-label">On Leave</div>
            <div class="stat-value">${stats.onLeave}</div>
            <div class="stat-foot">temporarily away</div>
        </div>
        <div class="stat-card" style="--accent:#F5A623">
            <div class="stat-label">Monthly Payroll</div>
            <div class="stat-value" style="font-size:22px">${formatCurrency(stats.totalMonthlyPayroll)}</div>
            <div class="stat-foot">avg ${formatCurrency(stats.averageSalary)} / employee</div>
        </div>
    `;
}

function renderDeptBars(dist, total) {
    const container = document.getElementById('deptDistribution');
    const entries = Object.entries(dist || {});
    if (entries.length === 0) {
        container.innerHTML = '<p class="panel-sub">No department data yet.</p>';
        return;
    }
    container.innerHTML = entries.map(([name, count]) => {
        const pct = total > 0 ? Math.round((count / total) * 100) : 0;
        return `
            <div class="dept-row">
                <div class="dept-name">${escapeHtml(name)}</div>
                <div class="dept-bar-track"><div class="dept-bar-fill" style="width:${pct}%"></div></div>
                <div class="dept-count">${count}</div>
            </div>`;
    }).join('');
}

function renderRecent(employees) {
    const tbody = document.getElementById('recentBody');
    if (!employees || employees.length === 0) {
        tbody.innerHTML = '<tr><td colspan="5" class="empty-state">No employees yet.</td></tr>';
        return;
    }
    const recent = [...employees].sort((a, b) => b.id - a.id).slice(0, 6);
    tbody.innerHTML = recent.map(e => `
        <tr>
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
            <td><span class="badge badge-${e.status}">${e.status.replace('_',' ')}</span></td>
            <td>${formatDate(e.dateOfJoining)}</td>
        </tr>
    `).join('');
}
</script>

<%@ include file="_footer.jsp" %>

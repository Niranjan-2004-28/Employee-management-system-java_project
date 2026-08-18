<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Employee Form · EmployeeHub" scope="request"/>
<%@ include file="_header.jsp" %>

<div class="page-head">
    <div>
        <p class="eyebrow" id="formEyebrow">New Record</p>
        <h1 class="page-title" id="formTitle">Add Employee</h1>
        <p class="page-sub" id="formSub">Fill in the details below to add a new employee to the system.</p>
    </div>
</div>

<div class="panel" style="max-width: 780px;">
    <form id="employeeForm" novalidate>
        <input type="hidden" id="employeeId">
        <div class="form-grid">
            <div class="form-group">
                <label class="form-label" for="firstName">First name</label>
                <input type="text" id="firstName" placeholder="Aarav" required>
                <div class="form-error" data-error-for="firstName"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="lastName">Last name</label>
                <input type="text" id="lastName" placeholder="Sharma" required>
                <div class="form-error" data-error-for="lastName"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="email">Email address</label>
                <input type="email" id="email" placeholder="aarav.sharma@company.com" required>
                <div class="form-error" data-error-for="email"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="phoneNumber">Phone number</label>
                <input type="tel" id="phoneNumber" placeholder="9876543210" maxlength="10" required>
                <div class="form-error" data-error-for="phoneNumber"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="department">Department</label>
                <input type="text" id="department" placeholder="Engineering" list="deptSuggestions" required>
                <datalist id="deptSuggestions"></datalist>
                <div class="form-error" data-error-for="department"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="designation">Designation</label>
                <input type="text" id="designation" placeholder="Software Engineer" required>
                <div class="form-error" data-error-for="designation"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="salary">Monthly salary (₹)</label>
                <input type="number" id="salary" placeholder="75000" min="1" step="0.01" required>
                <div class="form-error" data-error-for="salary"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="dateOfJoining">Date of joining</label>
                <input type="date" id="dateOfJoining" required>
                <div class="form-error" data-error-for="dateOfJoining"></div>
            </div>
            <div class="form-group full" id="statusGroup" style="display:none;">
                <label class="form-label" for="status">Status</label>
                <select id="status">
                    <option value="ACTIVE">Active</option>
                    <option value="INACTIVE">Inactive</option>
                    <option value="ON_LEAVE">On Leave</option>
                    <option value="TERMINATED">Terminated</option>
                </select>
            </div>
        </div>

        <div class="form-actions">
            <a href="${pageContext.request.contextPath}/employees" class="btn btn-secondary">Cancel</a>
            <button type="submit" class="btn btn-primary" id="submitBtn">Save Employee</button>
        </div>
    </form>
</div>

<script>
const params = new URLSearchParams(window.location.search);
const editId = params.get('id');
const isEdit = !!editId;

if (isEdit) {
    document.getElementById('formEyebrow').textContent = 'Edit Record';
    document.getElementById('formTitle').textContent = 'Edit Employee';
    document.getElementById('formSub').textContent = 'Update this employee\'s details below.';
    document.getElementById('submitBtn').textContent = 'Update Employee';
    document.getElementById('statusGroup').style.display = 'flex';
    loadEmployeeForEdit(editId);
}

// Populate department suggestions
Api.departments().then(res => {
    document.getElementById('deptSuggestions').innerHTML =
        res.data.map(d => `<option value="${escapeHtml(d)}">`).join('');
}).catch(() => {});

async function loadEmployeeForEdit(id) {
    try {
        const res = await Api.getById(id);
        const e = res.data;
        document.getElementById('employeeId').value = e.id;
        document.getElementById('firstName').value = e.firstName;
        document.getElementById('lastName').value = e.lastName;
        document.getElementById('email').value = e.email;
        document.getElementById('phoneNumber').value = e.phoneNumber;
        document.getElementById('department').value = e.department;
        document.getElementById('designation').value = e.designation;
        document.getElementById('salary').value = e.salary;
        document.getElementById('dateOfJoining').value = e.dateOfJoining;
        document.getElementById('status').value = e.status;
    } catch (err) {
        showToast(err.message, 'error');
    }
}

function clearErrors() {
    document.querySelectorAll('.form-error').forEach(el => el.textContent = '');
}

function validateClientSide(data) {
    const errors = {};
    if (!data.firstName || data.firstName.length < 2) errors.firstName = 'Enter at least 2 characters.';
    if (!data.lastName || data.lastName.length < 2) errors.lastName = 'Enter at least 2 characters.';
    if (!/^\S+@\S+\.\S+$/.test(data.email)) errors.email = 'Enter a valid email address.';
    if (!/^[0-9]{10}$/.test(data.phoneNumber)) errors.phoneNumber = 'Enter a 10-digit phone number.';
    if (!data.department) errors.department = 'Department is required.';
    if (!data.designation) errors.designation = 'Designation is required.';
    if (!data.salary || data.salary <= 0) errors.salary = 'Enter a valid salary.';
    if (!data.dateOfJoining) errors.dateOfJoining = 'Date of joining is required.';
    return errors;
}

document.getElementById('employeeForm').addEventListener('submit', async (evt) => {
    evt.preventDefault();
    clearErrors();

    const data = {
        firstName: document.getElementById('firstName').value.trim(),
        lastName: document.getElementById('lastName').value.trim(),
        email: document.getElementById('email').value.trim(),
        phoneNumber: document.getElementById('phoneNumber').value.trim(),
        department: document.getElementById('department').value.trim(),
        designation: document.getElementById('designation').value.trim(),
        salary: parseFloat(document.getElementById('salary').value),
        dateOfJoining: document.getElementById('dateOfJoining').value,
        status: isEdit ? document.getElementById('status').value : 'ACTIVE'
    };

    const errors = validateClientSide(data);
    if (Object.keys(errors).length > 0) {
        Object.entries(errors).forEach(([field, msg]) => {
            const el = document.querySelector(`[data-error-for="${field}"]`);
            if (el) el.textContent = msg;
        });
        return;
    }

    const submitBtn = document.getElementById('submitBtn');
    submitBtn.disabled = true;
    submitBtn.textContent = 'Saving…';

    try {
        if (isEdit) {
            await Api.update(editId, data);
            showToast('Employee updated successfully');
        } else {
            await Api.create(data);
            showToast('Employee added successfully');
        }
        setTimeout(() => {
            window.location.href = `${window.APP_CONTEXT_PATH}/employees`;
        }, 500);
    } catch (err) {
        showToast(err.message, 'error');
        submitBtn.disabled = false;
        submitBtn.textContent = isEdit ? 'Update Employee' : 'Save Employee';
    }
});
</script>

<%@ include file="_footer.jsp" %>

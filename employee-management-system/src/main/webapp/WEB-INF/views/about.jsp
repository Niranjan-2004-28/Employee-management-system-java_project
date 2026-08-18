<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="About · EmployeeHub" scope="request"/>
<%@ include file="_header.jsp" %>

<div class="page-head">
    <div>
        <p class="eyebrow">Architecture</p>
        <h1 class="page-title">How this system is built</h1>
        <p class="page-sub">A layered Spring MVC application packaged as a single deployable WAR.</p>
    </div>
</div>

<div class="panel">
    <h3 class="panel-title">Tech Stack</h3>
    <p class="panel-sub">Every layer is wired with pure Java configuration — no XML.</p>
    <div class="form-grid">
        <div class="form-group">
            <span class="form-label">Backend</span>
            <span class="form-hint">Spring MVC 6, Spring Data JPA, Hibernate 6, HikariCP</span>
        </div>
        <div class="form-group">
            <span class="form-label">Frontend</span>
            <span class="form-hint">JSP + JSTL views, vanilla JS (fetch API), custom CSS design system</span>
        </div>
        <div class="form-group">
            <span class="form-label">Database</span>
            <span class="form-hint">H2 in-memory (default) — swap to MySQL via application.properties</span>
        </div>
        <div class="form-group">
            <span class="form-label">Build & Packaging</span>
            <span class="form-hint">Maven → single deployable WAR for Tomcat / any servlet container</span>
        </div>
        <div class="form-group">
            <span class="form-label">Validation</span>
            <span class="form-hint">Jakarta Bean Validation on both DTO (server) and form (client)</span>
        </div>
        <div class="form-group">
            <span class="form-label">Error Handling</span>
            <span class="form-hint">Centralized @ControllerAdvice returning consistent JSON envelopes</span>
        </div>
    </div>
</div>

<div class="panel">
    <h3 class="panel-title">Request Flow</h3>
    <p class="panel-sub">Frontend JSP pages call the JSON REST API via fetch(); the API layer is fully decoupled from the view layer.</p>
    <div class="table-wrap">
        <table class="data-table">
            <thead><tr><th>Layer</th><th>Responsibility</th><th>Key Classes</th></tr></thead>
            <tbody>
            <tr><td>Controller</td><td>HTTP routing, request/response mapping</td><td class="emp-email">EmployeeRestController, HomeController</td></tr>
            <tr><td>Service</td><td>Business logic, transactions, DTO mapping</td><td class="emp-email">EmployeeService / EmployeeServiceImpl</td></tr>
            <tr><td>Repository</td><td>Data access via Spring Data JPA</td><td class="emp-email">EmployeeRepository</td></tr>
            <tr><td>Model</td><td>JPA entities mapped to the relational schema</td><td class="emp-email">Employee, Department</td></tr>
            <tr><td>Config</td><td>Container wiring — datasource, JPA, MVC, servlet bootstrap</td><td class="emp-email">RootConfig, WebConfig, WebAppInitializer</td></tr>
            </tbody>
        </table>
    </div>
</div>

<div class="panel">
    <h3 class="panel-title">REST API Reference</h3>
    <div class="table-wrap">
        <table class="data-table">
            <thead><tr><th>Method</th><th>Endpoint</th><th>Description</th></tr></thead>
            <tbody>
            <tr><td><span class="badge badge-ACTIVE">GET</span></td><td class="emp-email">/api/employees</td><td>List all employees</td></tr>
            <tr><td><span class="badge badge-ACTIVE">GET</span></td><td class="emp-email">/api/employees/{id}</td><td>Get one employee</td></tr>
            <tr><td><span class="badge badge-ON_LEAVE">POST</span></td><td class="emp-email">/api/employees</td><td>Create employee</td></tr>
            <tr><td><span class="badge badge-INACTIVE">PUT</span></td><td class="emp-email">/api/employees/{id}</td><td>Update employee</td></tr>
            <tr><td><span class="badge badge-TERMINATED">DELETE</span></td><td class="emp-email">/api/employees/{id}</td><td>Delete employee</td></tr>
            <tr><td><span class="badge badge-ACTIVE">GET</span></td><td class="emp-email">/api/employees/search?keyword=</td><td>Search employees</td></tr>
            <tr><td><span class="badge badge-ACTIVE">GET</span></td><td class="emp-email">/api/employees/stats</td><td>Dashboard aggregate stats</td></tr>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="_footer.jsp" %>

<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${pageTitle != null ? pageTitle : 'Employee Management System'}</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <link rel="icon" href="data:image/svg+xml;utf8,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Ctext y='.9em' font-size='90'%3E%F0%9F%91%A5%3C/text%3E%3C/svg%3E">
    <script>window.APP_CONTEXT_PATH = '${pageContext.request.contextPath}';</script>
</head>
<body>
<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/dashboard" class="brand">
            <span class="brand-mark">EMS</span>
            <span class="brand-text">Employee<strong>Hub</strong></span>
        </a>
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/dashboard" class="nav-link">Dashboard</a>
            <a href="${pageContext.request.contextPath}/employees" class="nav-link">Employees</a>
            <a href="${pageContext.request.contextPath}/employees/add" class="nav-link">Add Employee</a>
            <a href="${pageContext.request.contextPath}/about" class="nav-link">About</a>
        </div>
        <a href="${pageContext.request.contextPath}/employees/add" class="btn btn-primary nav-cta">+ New Employee</a>
    </div>
</nav>
<main class="page-shell">

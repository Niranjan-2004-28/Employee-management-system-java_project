# Employee Management System

A full-stack **Java web application** built with **Spring MVC + Spring Data JPA + Hibernate**, packaged as a Maven **WAR**, with a **JSP/vanilla-JS frontend** and a clean **layered REST backend**. Designed to be a strong, talkable portfolio project for interviews.

---

## ✨ Features

- Full CRUD on employees (create, read, update, delete)
- Live search + department/status filters (client-side, backed by a server-side search endpoint too)
- Dashboard with aggregate stats (headcount, payroll, department distribution) computed via JPQL
- Server-side validation (Jakarta Bean Validation) **and** client-side validation
- Centralized exception handling (`@ControllerAdvice`) with consistent JSON error responses
- Clean **3-tier architecture**: Controller → Service → Repository → Entity
- Pure Java Spring configuration (no `web.xml`, no XML bean wiring)
- Ships with an embedded **H2** in-memory database (zero setup) — one property change to point at **MySQL**
- Seed data on startup so the demo is instantly usable
- Unit tests for the service layer with **JUnit 5 + Mockito**
- Distinctive, hand-built frontend (no Bootstrap default look) — dark "ops console" design system

---

## 🧱 Tech Stack

| Layer          | Technology                                             |
|----------------|---------------------------------------------------------|
| Backend        | Spring MVC 6, Spring Data JPA, Hibernate 6, HikariCP    |
| Frontend       | JSP + JSTL, vanilla JavaScript (`fetch`), custom CSS    |
| Database       | H2 (default, in-memory) / MySQL (optional)              |
| Validation     | Jakarta Bean Validation (Hibernate Validator)            |
| Build          | Maven → WAR                                             |
| Testing        | JUnit 5, Mockito                                         |
| Server         | Any Servlet 6.0-compatible container (Tomcat 10+, etc.) |

---

## 📁 Project Structure

```
employee-management-system/
├── pom.xml
├── README.md
└── src/
    ├── main/
    │   ├── java/com/interview/ems/
    │   │   ├── config/          # RootConfig, WebConfig, WebAppInitializer, DataInitializer
    │   │   ├── controller/      # EmployeeRestController (JSON API), HomeController (views)
    │   │   ├── dto/             # EmployeeDTO, ApiResponse<T>
    │   │   ├── exception/       # Custom exceptions + GlobalExceptionHandler
    │   │   ├── model/           # Employee, Department (JPA entities)
    │   │   ├── repository/      # Spring Data JPA repositories
    │   │   └── service/         # EmployeeService + impl
    │   ├── resources/
    │   │   ├── application.properties
    │   │   └── logback.xml
    │   └── webapp/
    │       ├── WEB-INF/views/   # dashboard.jsp, employees.jsp, employee-form.jsp, about.jsp
    │       └── resources/       # css/style.css, js/api.js
    └── test/java/com/interview/ems/
        └── EmployeeServiceTest.java
```

---

## 🚀 Getting Started

### Prerequisites
- JDK 17+
- Maven 3.6+
- (Optional) Apache Tomcat 10+ if you want to deploy the WAR manually, or use the built-in Maven Tomcat plugin

### 1. Build the WAR

```bash
mvn clean package
```

This produces `target/employee-management-system.war`.

### 2. Run it — two options

**Option A — Quick run with the embedded Maven Tomcat plugin (fastest for a demo):**

```bash
mvn tomcat7:run
```

Then open **http://localhost:8080/ems/dashboard**

**Option B — Deploy the WAR to a standalone Tomcat 10+:**

```bash
cp target/employee-management-system.war $CATALINA_HOME/webapps/
$CATALINA_HOME/bin/startup.sh
```

Then open **http://localhost:8080/employee-management-system/dashboard**

> The app uses an embedded H2 database by default, so there is **zero database setup** required — sample employees are seeded automatically on first startup.

### 3. Switch to MySQL (optional)

Edit `src/main/resources/application.properties`: comment out the H2 block and uncomment the MySQL block, then set your credentials. Recompile and redeploy.

---

## 🔌 REST API

Base path: `/api/employees`

| Method | Endpoint                         | Description                    |
|--------|-----------------------------------|---------------------------------|
| GET    | `/api/employees`                  | List all employees              |
| GET    | `/api/employees/{id}`             | Get one employee                |
| POST   | `/api/employees`                  | Create an employee              |
| PUT    | `/api/employees/{id}`             | Update an employee              |
| DELETE | `/api/employees/{id}`             | Delete an employee              |
| GET    | `/api/employees/search?keyword=`  | Search by name/email/department |
| GET    | `/api/employees/department/{d}`   | Filter by department            |
| GET    | `/api/employees/departments`      | List distinct department names  |
| GET    | `/api/employees/stats`            | Dashboard aggregate stats       |

All responses are wrapped in a consistent envelope:

```json
{
  "success": true,
  "message": "Employees fetched successfully",
  "data": [ ... ],
  "timestamp": "2026-08-18T10:15:00"
}
```

---

## 🧪 Running Tests

```bash
mvn test
```

---

## 🎤 Interview Talking Points

- **Why Java config instead of `web.xml`?** Shows familiarity with modern Spring (`WebApplicationInitializer`), avoids XML boilerplate, and is testable/type-safe.
- **Why DTOs instead of exposing entities directly?** Decouples the API contract from the persistence model — you can change the DB schema without breaking the frontend, and it avoids leaking JPA proxy/lazy-loading issues into JSON.
- **Why a service interface + impl?** Supports dependency inversion — the controller depends on an abstraction, making it trivial to mock in unit tests (see `EmployeeServiceTest`).
- **Why `@ControllerAdvice`?** Centralizes error handling so every endpoint returns a consistent, predictable error shape instead of scattering try/catch everywhere.
- **Why H2 by default?** Makes the project runnable by anyone in seconds with no external dependency, while still demonstrating you know how to wire a production datasource (HikariCP + MySQL) — just a properties change away.
- **What would you add for production?** Spring Security for auth, pagination on the employee list, DB migrations (Flyway/Liquibase instead of `hibernate.hbm2ddl.auto=update`), integration tests with Testcontainers, and API documentation via springdoc-openapi.

---

## 📸 Pages

- `/dashboard` — stats overview, department distribution, recent hires
- `/employees` — searchable/filterable employee directory with edit/delete
- `/employees/add` — add employee form with validation
- `/employees/edit?id={id}` — edit employee form
- `/about` — architecture walkthrough (great for a live interview demo)

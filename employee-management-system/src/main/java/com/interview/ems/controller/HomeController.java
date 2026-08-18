package com.interview.ems.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Serves the JSP pages (frontend views). The frontend calls the
 * REST API (/api/employees/**) via JavaScript fetch() for all data operations.
 */
@Controller
public class HomeController {

    @GetMapping({"/", "/dashboard"})
    public String dashboard() {
        return "dashboard";
    }

    @GetMapping("/employees")
    public String employeeList() {
        return "employees";
    }

    @GetMapping("/employees/add")
    public String addEmployee() {
        return "employee-form";
    }

    @GetMapping("/employees/edit")
    public String editEmployee() {
        return "employee-form";
    }

    @GetMapping("/about")
    public String about() {
        return "about";
    }
}

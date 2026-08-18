package com.interview.ems.config;

import com.interview.ems.model.Employee;
import com.interview.ems.repository.EmployeeRepository;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.time.LocalDate;

/**
 * Seeds the in-memory H2 database with sample employees so the app
 * is immediately demo-ready after startup (great for interview walkthroughs).
 */
@Component
public class DataInitializer {

    @Autowired
    private EmployeeRepository employeeRepository;

    @PostConstruct
    public void init() {
        if (employeeRepository.count() > 0) return;

        employeeRepository.save(emp("Aarav", "Sharma", "aarav.sharma@company.com", "9876543210",
                "Engineering", "Senior Software Engineer", 95000.0, LocalDate.of(2021, 3, 15), Employee.EmployeeStatus.ACTIVE));

        employeeRepository.save(emp("Priya", "Nair", "priya.nair@company.com", "9876543211",
                "Engineering", "Backend Developer", 78000.0, LocalDate.of(2022, 6, 1), Employee.EmployeeStatus.ACTIVE));

        employeeRepository.save(emp("Rohan", "Verma", "rohan.verma@company.com", "9876543212",
                "Product", "Product Manager", 105000.0, LocalDate.of(2020, 1, 10), Employee.EmployeeStatus.ACTIVE));

        employeeRepository.save(emp("Sneha", "Iyer", "sneha.iyer@company.com", "9876543213",
                "Design", "UI/UX Designer", 72000.0, LocalDate.of(2023, 2, 20), Employee.EmployeeStatus.ON_LEAVE));

        employeeRepository.save(emp("Karan", "Mehta", "karan.mehta@company.com", "9876543214",
                "Human Resources", "HR Manager", 68000.0, LocalDate.of(2019, 11, 5), Employee.EmployeeStatus.ACTIVE));

        employeeRepository.save(emp("Ananya", "Reddy", "ananya.reddy@company.com", "9876543215",
                "Engineering", "DevOps Engineer", 88000.0, LocalDate.of(2022, 9, 12), Employee.EmployeeStatus.ACTIVE));

        employeeRepository.save(emp("Vikram", "Singh", "vikram.singh@company.com", "9876543216",
                "Sales", "Sales Executive", 60000.0, LocalDate.of(2023, 7, 1), Employee.EmployeeStatus.INACTIVE));

        employeeRepository.save(emp("Divya", "Krishnan", "divya.krishnan@company.com", "9876543217",
                "Finance", "Financial Analyst", 75000.0, LocalDate.of(2021, 10, 18), Employee.EmployeeStatus.ACTIVE));
    }

    private Employee emp(String first, String last, String email, String phone, String dept,
                          String designation, Double salary, LocalDate doj, Employee.EmployeeStatus status) {
        Employee e = new Employee();
        e.setFirstName(first);
        e.setLastName(last);
        e.setEmail(email);
        e.setPhoneNumber(phone);
        e.setDepartment(dept);
        e.setDesignation(designation);
        e.setSalary(salary);
        e.setDateOfJoining(doj);
        e.setStatus(status);
        return e;
    }
}

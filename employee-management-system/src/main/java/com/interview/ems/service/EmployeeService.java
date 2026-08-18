package com.interview.ems.service;

import com.interview.ems.dto.EmployeeDTO;

import java.util.List;
import java.util.Map;

public interface EmployeeService {

    EmployeeDTO createEmployee(EmployeeDTO employeeDTO);

    EmployeeDTO getEmployeeById(Long id);

    List<EmployeeDTO> getAllEmployees();

    EmployeeDTO updateEmployee(Long id, EmployeeDTO employeeDTO);

    void deleteEmployee(Long id);

    List<EmployeeDTO> searchEmployees(String keyword);

    List<EmployeeDTO> getEmployeesByDepartment(String department);

    List<String> getAllDepartmentNames();

    Map<String, Object> getDashboardStats();
}

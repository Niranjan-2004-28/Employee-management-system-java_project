package com.interview.ems.service.impl;

import com.interview.ems.dto.EmployeeDTO;
import com.interview.ems.exception.DuplicateResourceException;
import com.interview.ems.exception.ResourceNotFoundException;
import com.interview.ems.model.Employee;
import com.interview.ems.repository.EmployeeRepository;
import com.interview.ems.service.EmployeeService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Transactional
public class EmployeeServiceImpl implements EmployeeService {

    private static final Logger logger = LoggerFactory.getLogger(EmployeeServiceImpl.class);

    private final EmployeeRepository employeeRepository;

    @Autowired
    public EmployeeServiceImpl(EmployeeRepository employeeRepository) {
        this.employeeRepository = employeeRepository;
    }

    @Override
    public EmployeeDTO createEmployee(EmployeeDTO dto) {
        logger.info("Creating new employee with email: {}", dto.getEmail());
        if (employeeRepository.existsByEmail(dto.getEmail())) {
            throw new DuplicateResourceException("Employee already exists with email: " + dto.getEmail());
        }
        Employee employee = toEntity(dto);
        Employee saved = employeeRepository.save(employee);
        logger.info("Employee created successfully with id: {}", saved.getId());
        return toDTO(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public EmployeeDTO getEmployeeById(Long id) {
        Employee employee = employeeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Employee", "id", id));
        return toDTO(employee);
    }

    @Override
    @Transactional(readOnly = true)
    public List<EmployeeDTO> getAllEmployees() {
        return employeeRepository.findAll().stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }

    @Override
    public EmployeeDTO updateEmployee(Long id, EmployeeDTO dto) {
        Employee existing = employeeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Employee", "id", id));

        // If email changed, verify uniqueness
        if (!existing.getEmail().equalsIgnoreCase(dto.getEmail())
                && employeeRepository.existsByEmail(dto.getEmail())) {
            throw new DuplicateResourceException("Another employee already uses email: " + dto.getEmail());
        }

        existing.setFirstName(dto.getFirstName());
        existing.setLastName(dto.getLastName());
        existing.setEmail(dto.getEmail());
        existing.setPhoneNumber(dto.getPhoneNumber());
        existing.setDepartment(dto.getDepartment());
        existing.setDesignation(dto.getDesignation());
        existing.setSalary(dto.getSalary());
        existing.setDateOfJoining(dto.getDateOfJoining());
        if (dto.getStatus() != null) {
            existing.setStatus(Employee.EmployeeStatus.valueOf(dto.getStatus()));
        }

        Employee updated = employeeRepository.save(existing);
        logger.info("Employee updated successfully with id: {}", updated.getId());
        return toDTO(updated);
    }

    @Override
    public void deleteEmployee(Long id) {
        Employee employee = employeeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Employee", "id", id));
        employeeRepository.delete(employee);
        logger.info("Employee deleted successfully with id: {}", id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<EmployeeDTO> searchEmployees(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return getAllEmployees();
        }
        return employeeRepository.searchEmployees(keyword.trim()).stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<EmployeeDTO> getEmployeesByDepartment(String department) {
        return employeeRepository.findByDepartmentIgnoreCase(department).stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<String> getAllDepartmentNames() {
        return employeeRepository.findAllDepartments();
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new LinkedHashMap<>();
        List<Employee> all = employeeRepository.findAll();

        stats.put("totalEmployees", all.size());
        stats.put("activeEmployees", all.stream()
                .filter(e -> e.getStatus() == Employee.EmployeeStatus.ACTIVE).count());
        stats.put("onLeave", all.stream()
                .filter(e -> e.getStatus() == Employee.EmployeeStatus.ON_LEAVE).count());

        double totalSalary = all.stream().mapToDouble(Employee::getSalary).sum();
        stats.put("totalMonthlyPayroll", Math.round(totalSalary * 100.0) / 100.0);
        stats.put("averageSalary", all.isEmpty() ? 0 : Math.round((totalSalary / all.size()) * 100.0) / 100.0);

        Map<String, Long> deptCounts = new LinkedHashMap<>();
        for (String dept : employeeRepository.findAllDepartments()) {
            deptCounts.put(dept, employeeRepository.countByDepartment(dept));
        }
        stats.put("departmentDistribution", deptCounts);

        return stats;
    }

    // ---------- Mapping helpers ----------

    private EmployeeDTO toDTO(Employee e) {
        EmployeeDTO dto = new EmployeeDTO();
        dto.setId(e.getId());
        dto.setFirstName(e.getFirstName());
        dto.setLastName(e.getLastName());
        dto.setEmail(e.getEmail());
        dto.setPhoneNumber(e.getPhoneNumber());
        dto.setDepartment(e.getDepartment());
        dto.setDesignation(e.getDesignation());
        dto.setSalary(e.getSalary());
        dto.setDateOfJoining(e.getDateOfJoining());
        dto.setStatus(e.getStatus() != null ? e.getStatus().name() : null);
        return dto;
    }

    private Employee toEntity(EmployeeDTO dto) {
        Employee e = new Employee();
        e.setFirstName(dto.getFirstName());
        e.setLastName(dto.getLastName());
        e.setEmail(dto.getEmail());
        e.setPhoneNumber(dto.getPhoneNumber());
        e.setDepartment(dto.getDepartment());
        e.setDesignation(dto.getDesignation());
        e.setSalary(dto.getSalary());
        e.setDateOfJoining(dto.getDateOfJoining());
        if (dto.getStatus() != null) {
            e.setStatus(Employee.EmployeeStatus.valueOf(dto.getStatus()));
        }
        return e;
    }
}

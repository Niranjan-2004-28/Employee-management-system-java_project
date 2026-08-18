package com.interview.ems;

import com.interview.ems.dto.EmployeeDTO;
import com.interview.ems.exception.DuplicateResourceException;
import com.interview.ems.exception.ResourceNotFoundException;
import com.interview.ems.model.Employee;
import com.interview.ems.repository.EmployeeRepository;
import com.interview.ems.service.impl.EmployeeServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EmployeeServiceTest {

    @Mock
    private EmployeeRepository employeeRepository;

    @InjectMocks
    private EmployeeServiceImpl employeeService;

    private Employee sampleEmployee;
    private EmployeeDTO sampleDTO;

    @BeforeEach
    void setUp() {
        sampleEmployee = new Employee();
        sampleEmployee.setId(1L);
        sampleEmployee.setFirstName("Aarav");
        sampleEmployee.setLastName("Sharma");
        sampleEmployee.setEmail("aarav.sharma@company.com");
        sampleEmployee.setPhoneNumber("9876543210");
        sampleEmployee.setDepartment("Engineering");
        sampleEmployee.setDesignation("Software Engineer");
        sampleEmployee.setSalary(75000.0);
        sampleEmployee.setDateOfJoining(LocalDate.of(2023, 1, 15));
        sampleEmployee.setStatus(Employee.EmployeeStatus.ACTIVE);

        sampleDTO = new EmployeeDTO();
        sampleDTO.setFirstName("Aarav");
        sampleDTO.setLastName("Sharma");
        sampleDTO.setEmail("aarav.sharma@company.com");
        sampleDTO.setPhoneNumber("9876543210");
        sampleDTO.setDepartment("Engineering");
        sampleDTO.setDesignation("Software Engineer");
        sampleDTO.setSalary(75000.0);
        sampleDTO.setDateOfJoining(LocalDate.of(2023, 1, 15));
    }

    @Test
    void createEmployee_savesSuccessfully_whenEmailIsUnique() {
        when(employeeRepository.existsByEmail(sampleDTO.getEmail())).thenReturn(false);
        when(employeeRepository.save(any(Employee.class))).thenReturn(sampleEmployee);

        EmployeeDTO result = employeeService.createEmployee(sampleDTO);

        assertNotNull(result);
        assertEquals("Aarav", result.getFirstName());
        verify(employeeRepository, times(1)).save(any(Employee.class));
    }

    @Test
    void createEmployee_throwsException_whenEmailAlreadyExists() {
        when(employeeRepository.existsByEmail(sampleDTO.getEmail())).thenReturn(true);

        assertThrows(DuplicateResourceException.class, () -> employeeService.createEmployee(sampleDTO));
        verify(employeeRepository, never()).save(any(Employee.class));
    }

    @Test
    void getEmployeeById_returnsEmployee_whenFound() {
        when(employeeRepository.findById(1L)).thenReturn(Optional.of(sampleEmployee));

        EmployeeDTO result = employeeService.getEmployeeById(1L);

        assertEquals("aarav.sharma@company.com", result.getEmail());
    }

    @Test
    void getEmployeeById_throwsException_whenNotFound() {
        when(employeeRepository.findById(99L)).thenReturn(Optional.empty());

        assertThrows(ResourceNotFoundException.class, () -> employeeService.getEmployeeById(99L));
    }

    @Test
    void getAllEmployees_returnsMappedList() {
        when(employeeRepository.findAll()).thenReturn(List.of(sampleEmployee));

        List<EmployeeDTO> result = employeeService.getAllEmployees();

        assertEquals(1, result.size());
        assertEquals("Sharma", result.get(0).getLastName());
    }

    @Test
    void deleteEmployee_removesRecord_whenExists() {
        when(employeeRepository.findById(1L)).thenReturn(Optional.of(sampleEmployee));
        doNothing().when(employeeRepository).delete(sampleEmployee);

        employeeService.deleteEmployee(1L);

        verify(employeeRepository, times(1)).delete(sampleEmployee);
    }

    @Test
    void updateEmployee_throwsException_whenIdDoesNotExist() {
        when(employeeRepository.findById(1L)).thenReturn(Optional.empty());

        assertThrows(ResourceNotFoundException.class, () -> employeeService.updateEmployee(1L, sampleDTO));
    }
}

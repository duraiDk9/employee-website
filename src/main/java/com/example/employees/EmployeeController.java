package com.example.employees;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;

import java.sql.Statement;
import java.util.List;

@RestController
@RequestMapping("/api/employees")
public class EmployeeController {
    private final JdbcTemplate jdbc;

    public EmployeeController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @GetMapping
    public List<Employee> list() {
        return jdbc.query("SELECT id, name, email, department, job_title FROM employees ORDER BY id DESC",
                (rs, row) -> new Employee(rs.getLong("id"), rs.getString("name"), rs.getString("email"),
                        rs.getString("department"), rs.getString("job_title")));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Employee create(@Valid @RequestBody Employee input) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement(
                    "INSERT INTO employees (name, email, department, job_title) VALUES (?, ?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, input.name().trim());
            statement.setString(2, input.email().trim());
            statement.setString(3, input.department().trim());
            statement.setString(4, input.jobTitle().trim());
            return statement;
        }, keyHolder);
        Long id = keyHolder.getKey().longValue();
        return new Employee(id, input.name().trim(), input.email().trim(), input.department().trim(), input.jobTitle().trim());
    }
}

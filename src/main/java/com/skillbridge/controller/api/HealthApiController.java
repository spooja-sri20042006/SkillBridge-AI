package com.skillbridge.controller.api;

import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class HealthApiController {

    private final JdbcTemplate jdbcTemplate;

    public HealthApiController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", "UP");
        body.put("application", "SkillBridge AI");
        body.put("version", "1.0.0-SNAPSHOT");
        body.put("timestamp", Instant.now().toString());
        body.put("database", checkDatabase());
        return ResponseEntity.ok(body);
    }

    private String checkDatabase() {
        if (jdbcTemplate == null) {
            return "NOT_CONFIGURED";
        }
        try {
            Integer result = jdbcTemplate.queryForObject("SELECT 1", Integer.class);
            return (result != null && result == 1) ? "UP" : "DOWN";
        } catch (Exception ex) {
            return "UNAVAILABLE";
        }
    }
}

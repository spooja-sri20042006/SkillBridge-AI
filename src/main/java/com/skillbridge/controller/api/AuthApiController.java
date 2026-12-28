package com.skillbridge.controller.api;

import com.skillbridge.dao.UserDao;
import com.skillbridge.model.User;
import com.skillbridge.security.SessionAuthInterceptor;
import com.skillbridge.service.AuthService;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthApiController {

    private final AuthService authService;
    private final UserDao userDao;

    public AuthApiController(AuthService authService, UserDao userDao) {
        this.authService = authService;
        this.userDao = userDao;
    }

    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(@RequestBody Map<String, Object> body, HttpSession session) {
        String fullName = str(body.get("fullName"));
        String email = str(body.get("email"));
        String password = str(body.get("password"));
        String department = str(body.get("department"));
        Integer year = body.get("academicYear") instanceof Number n ? n.intValue() : null;
        String language = str(body.get("preferredLanguage"));

        User user = authService.register(fullName, email, password, department, year, language);
        bindSession(session, user);
        return ResponseEntity.status(HttpStatus.CREATED).body(safeUser(user));
    }

    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@RequestBody Map<String, Object> body, HttpSession session) {
        String email = str(body.get("email"));
        String password = str(body.get("password"));

        Optional<User> opt = authService.authenticate(email, password);
        if (opt.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("status", 401, "error", "Unauthorized", "message", "Invalid email or password."));
        }
        User user = opt.get();
        bindSession(session, user);
        return ResponseEntity.ok(safeUser(user));
    }

    @PostMapping("/logout")
    public ResponseEntity<Map<String, Object>> logout(HttpSession session) {
        session.invalidate();
        return ResponseEntity.ok(Map.of("message", "Logged out successfully."));
    }

    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> me(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        User user = userDao.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found."));
        return ResponseEntity.ok(safeUser(user));
    }

    private void bindSession(HttpSession session, User user) {
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_ID, user.getId());
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_NAME, user.getFullName());
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_ROLE, user.getRole());
    }

    private Map<String, Object> safeUser(User user) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", user.getId());
        m.put("fullName", user.getFullName());
        m.put("email", user.getEmail());
        m.put("role", user.getRole());
        m.put("department", user.getDepartment());
        m.put("academicYear", user.getAcademicYear());
        m.put("preferredLanguage", user.getPreferredLanguage());
        m.put("creditsBalance", user.getCreditsBalance());
        m.put("reliabilityScore", user.getReliabilityScore());
        m.put("averageRating", user.getAverageRating());
        m.put("mentorAvailable", user.isMentorAvailable());
        return m;
    }

    private String str(Object v) {
        return v == null ? null : String.valueOf(v).trim();
    }
}

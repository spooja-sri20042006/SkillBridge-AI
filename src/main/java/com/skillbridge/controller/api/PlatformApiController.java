package com.skillbridge.controller.api;

import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.SkillDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.security.SessionAuthInterceptor;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class PlatformApiController {

    private final UserDao userDao;
    private final SkillDao skillDao;
    private final PlatformDao platformDao;

    public PlatformApiController(UserDao userDao, SkillDao skillDao, PlatformDao platformDao) {
        this.userDao = userDao;
        this.skillDao = skillDao;
        this.platformDao = platformDao;
    }

    @GetMapping("/wallet")
    public Map<String, Object> wallet(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return Map.of(
                "balance", userDao.getCreditsBalance(userId),
                "transactions", platformDao.findCreditTransactions(userId)
        );
    }

    @PostMapping("/reviews")
    public ResponseEntity<Map<String, Object>> addReview(@RequestBody Map<String, Object> body, HttpSession session) {
        Long reviewerId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long enrollmentId = ((Number) body.get("enrollmentId")).longValue();
        Long revieweeId = ((Number) body.get("revieweeId")).longValue();
        int rating = ((Number) body.get("rating")).intValue();
        String comment = body.get("comment") == null ? null : String.valueOf(body.get("comment"));
        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Rating must be between 1 and 5.");
        }
        platformDao.addReview(enrollmentId, reviewerId, revieweeId, rating, comment);
        userDao.updateRatingStats(revieweeId);
        return ResponseEntity.ok(Map.of("message", "Review submitted."));
    }

    @PostMapping("/assessments")
    public ResponseEntity<Map<String, Object>> addAssessment(@RequestBody Map<String, Object> body, HttpSession session) {
        Long learnerId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long enrollmentId = ((Number) body.get("enrollmentId")).longValue();
        Long topicId = body.get("topicId") instanceof Number n ? n.longValue() : null;
        double score = ((Number) body.get("scorePercent")).doubleValue();
        boolean passed = score >= 60.0;
        String remarks = body.get("remarks") == null ? null : String.valueOf(body.get("remarks"));
        platformDao.addAssessment(enrollmentId, topicId, learnerId, score, passed, remarks);
        return ResponseEntity.ok(Map.of("passed", passed, "scorePercent", score));
    }

    @GetMapping("/notifications")
    public List<Map<String, Object>> notifications(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return platformDao.findNotificationsForUser(userId);
    }

    @PostMapping("/notifications/{id}/read")
    public ResponseEntity<Map<String, Object>> markRead(@PathVariable("id") Long id, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        platformDao.markNotificationRead(userId, id);
        return ResponseEntity.ok(Map.of("message", "Marked as read."));
    }

    @PostMapping("/complaints")
    public ResponseEntity<Map<String, Object>> submitComplaint(@RequestBody Map<String, Object> body, HttpSession session) {
        Long reporterId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long againstUserId = body.get("againstUserId") instanceof Number n ? n.longValue() : null;
        Long enrollmentId = body.get("enrollmentId") instanceof Number n ? n.longValue() : null;
        String subject = String.valueOf(body.get("subject"));
        String description = String.valueOf(body.get("description"));
        platformDao.createComplaint(reporterId, againstUserId, enrollmentId, subject, description);
        return ResponseEntity.ok(Map.of("message", "Complaint submitted for admin review."));
    }

    @GetMapping("/admin/metrics")
    public Map<String, Object> adminMetrics() {
        return platformDao.getAdminMetrics();
    }

    @GetMapping("/admin/complaints")
    public List<Map<String, Object>> adminComplaints() {
        return platformDao.findAllComplaints();
    }

    @GetMapping("/admin/audit-logs")
    public List<Map<String, Object>> adminAuditLogs() {
        return platformDao.findRecentAuditLogs();
    }

    @PostMapping("/admin/skills")
    public ResponseEntity<Map<String, Object>> adminCreateSkill(@RequestBody Map<String, Object> body, HttpSession session) {
        Long adminId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Integer categoryId = ((Number) body.get("categoryId")).intValue();
        String name = String.valueOf(body.get("name"));
        String description = body.get("description") == null ? "" : String.valueOf(body.get("description"));
        String difficulty = body.get("difficultyLevel") == null ? "BEGINNER" : String.valueOf(body.get("difficultyLevel"));
        skillDao.createSkill(categoryId, name, description, difficulty);
        platformDao.logAudit(adminId, "SKILL_CREATED", "SKILL", null, "Created skill: " + name);
        return ResponseEntity.ok(Map.of("message", "Skill created."));
    }

    @GetMapping("/admin/users")
    public List<Map<String, Object>> adminUsers() {
        return platformDao.findSafeUserDirectory();
    }

    @PutMapping("/admin/users/{id}/status")
    public ResponseEntity<Map<String, Object>> adminToggleUser(@PathVariable("id") Long id,
                                                               @RequestBody Map<String, Object> body,
                                                               HttpSession session) {
        Long adminId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        boolean active = Boolean.TRUE.equals(body.get("active"));
        userDao.setUserActive(id, active);
        platformDao.logAudit(adminId, active ? "USER_ACTIVATED" : "USER_DEACTIVATED", "USER", id,
                "Updated active status to " + active);
        return ResponseEntity.ok(Map.of("message", "User status updated.", "active", active));
    }

    @PutMapping("/admin/complaints/{id}/resolve")
    public ResponseEntity<Map<String, Object>> adminResolveComplaint(@PathVariable("id") Long id,
                                                                     @RequestBody Map<String, Object> body,
                                                                     HttpSession session) {
        Long adminId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        String status = String.valueOf(body.getOrDefault("status", "RESOLVED")).toUpperCase();
        String note = body.get("adminNote") == null ? "Reviewed by admin" : String.valueOf(body.get("adminNote"));
        platformDao.resolveComplaint(id, status, note);
        platformDao.logAudit(adminId, "COMPLAINT_RESOLVED", "COMPLAINT", id, "Status=" + status);
        return ResponseEntity.ok(Map.of("message", "Complaint updated.", "status", status));
    }

    @GetMapping("/announcements")
    public List<Map<String, Object>> announcements() {
        return platformDao.findAnnouncements();
    }

    @PostMapping("/admin/announcements")
    public ResponseEntity<Map<String, Object>> createAnnouncement(@RequestBody Map<String, Object> body, HttpSession session) {
        Long adminId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        String title = String.valueOf(body.getOrDefault("title", "")).trim();
        String text = String.valueOf(body.getOrDefault("body", "")).trim();
        if (title.isBlank() || text.isBlank()) {
            throw new IllegalArgumentException("Title and announcement body are required.");
        }
        platformDao.createAnnouncement(title, text, adminId);
        platformDao.logAudit(adminId, "ANNOUNCEMENT_CREATED", "ANNOUNCEMENT", null, title);
        return ResponseEntity.ok(Map.of("message", "Announcement published."));
    }

    @GetMapping("/recovery/history")
    public List<Map<String, Object>> recoveryHistory() {
        return platformDao.findRecoveryHistory();
    }

    @GetMapping("/assessments/questions")
    public List<Map<String, Object>> assessmentQuestions(@RequestParam("skillId") Long skillId) {
        return platformDao.findAssessmentQuestions(skillId);
    }

    @GetMapping("/assessments/attempts")
    public List<Map<String, Object>> myAssessmentAttempts(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return platformDao.findAssessmentAttemptsByUser(userId);
    }

    @PostMapping("/assessments/submit")
    public ResponseEntity<Map<String, Object>> submitAssessment(@RequestBody Map<String, Object> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long skillId = ((Number) body.get("skillId")).longValue();
        @SuppressWarnings("unchecked")
        Map<String, String> answers = body.get("answers") instanceof Map<?, ?> m
                ? (Map<String, String>) m
                : Map.of();

        List<Map<String, Object>> key = platformDao.findAssessmentAnswerKey(skillId);
        if (key.isEmpty()) {
            throw new IllegalArgumentException("No MCQ questions found for this skill.");
        }
        int correct = 0;
        for (Map<String, Object> q : key) {
            String qId = String.valueOf(q.get("id"));
            String expected = String.valueOf(q.get("correct_option"));
            String submitted = answers.get(qId);
            if (expected.equalsIgnoreCase(submitted)) {
                correct++;
            }
        }
        double score = Math.round((correct * 10000.0) / key.size()) / 100.0;
        boolean passed = score >= 60.0;
        platformDao.saveAssessmentAttempt(skillId, userId, key.size(), correct, score, passed);
        return ResponseEntity.ok(Map.of(
                "totalQuestions", key.size(),
                "correctAnswers", correct,
                "scorePercent", score,
                "passed", passed,
                "note", "Practice score only; does not certify professional expertise."
        ));
    }

    @GetMapping(value = "/admin/reports/enrollments.csv", produces = "text/csv")
    public ResponseEntity<String> exportEnrollmentsCsv() {
        List<Map<String, Object>> rows = platformDao.findEnrollmentsForCsvExport();
        StringBuilder sb = new StringBuilder("ID,Learner,Mentor,Skill,Status,ProgressPercent,RecoveryCount,StartedAt\n");
        for (Map<String, Object> r : rows) {
            sb.append(csv(r.get("id"))).append(',')
              .append(csv(r.get("learner_name"))).append(',')
              .append(csv(r.get("mentor_name"))).append(',')
              .append(csv(r.get("skill_name"))).append(',')
              .append(csv(r.get("status"))).append(',')
              .append(csv(r.get("progress_percent"))).append(',')
              .append(csv(r.get("recovery_count"))).append(',')
              .append(csv(r.get("started_at"))).append('\n');
        }
        return ResponseEntity.ok()
                .header("Content-Disposition", "attachment; filename=skillbridge-enrollments.csv")
                .body(sb.toString());
    }

    private String csv(Object v) {
        if (v == null) return "";
        String s = String.valueOf(v).replace("\"", "\"\"");
        return (s.contains(",") || s.contains("\"") || s.contains("\n")) ? "\"" + s + "\"" : s;
    }
}

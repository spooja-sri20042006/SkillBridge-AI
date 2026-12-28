package com.skillbridge.dao;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Repository
public class PlatformDao {

    private final JdbcTemplate jdbcTemplate;

    public PlatformDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public void recordCreditTransaction(Long userId, Long enrollmentId, String txType, int amount, int balanceAfter, String description) {
        jdbcTemplate.update(
                "INSERT INTO credit_transactions (user_id, enrollment_id, tx_type, amount, balance_after, description) VALUES (?, ?, ?, ?, ?, ?)",
                userId, enrollmentId, txType, amount, balanceAfter, description);
    }

    public List<Map<String, Object>> findCreditTransactions(Long userId) {
        return jdbcTemplate.queryForList(
                "SELECT id, enrollment_id, tx_type, amount, balance_after, description, created_at " +
                        "FROM credit_transactions WHERE user_id = ? ORDER BY created_at DESC LIMIT 50",
                userId);
    }

    public void addReview(Long enrollmentId, Long reviewerId, Long revieweeId, int rating, String comment) {
        jdbcTemplate.update(
                "INSERT INTO reviews (enrollment_id, reviewer_id, reviewee_id, rating, comment) VALUES (?, ?, ?, ?, ?)",
                enrollmentId, reviewerId, revieweeId, rating, comment);
    }

    public void addAssessment(Long enrollmentId, Long topicId, Long learnerId, double scorePercent, boolean passed, String remarks) {
        jdbcTemplate.update(
                "INSERT INTO assessments (enrollment_id, topic_id, learner_id, score_percent, passed, remarks) VALUES (?, ?, ?, ?, ?, ?)",
                enrollmentId, topicId, learnerId, scorePercent, passed, remarks);
    }

    public void createNotification(Long userId, String title, String message, String type) {
        jdbcTemplate.update(
                "INSERT INTO notifications (user_id, title, message, notif_type, is_read) VALUES (?, ?, ?, ?, FALSE)",
                userId, title, message, type == null ? "INFO" : type);
    }

    public List<Map<String, Object>> findNotificationsForUser(Long userId) {
        return jdbcTemplate.queryForList(
                "SELECT id, title, message, notif_type, is_read, created_at FROM notifications WHERE user_id=? ORDER BY created_at DESC LIMIT 30",
                userId);
    }

    public void markNotificationRead(Long userId, Long notificationId) {
        jdbcTemplate.update("UPDATE notifications SET is_read=TRUE WHERE id=? AND user_id=?", notificationId, userId);
    }

    public void createComplaint(Long reporterId, Long againstUserId, Long enrollmentId, String subject, String description) {
        jdbcTemplate.update(
                "INSERT INTO complaints (reporter_id, against_user_id, enrollment_id, subject, description, status) VALUES (?, ?, ?, ?, ?, 'OPEN')",
                reporterId, againstUserId, enrollmentId, subject, description);
    }

    public List<Map<String, Object>> findAllComplaints() {
        return jdbcTemplate.queryForList(
                "SELECT c.*, u.full_name AS reporter_name FROM complaints c JOIN users u ON c.reporter_id = u.id ORDER BY c.created_at DESC");
    }

    public void resolveComplaint(Long complaintId, String status, String adminNote) {
        jdbcTemplate.update(
                "UPDATE complaints SET status=?, admin_note=?, resolved_at=NOW() WHERE id=?",
                status, adminNote, complaintId);
    }

    public void logAudit(Long actorUserId, String action, String entityType, Long entityId, String details) {
        jdbcTemplate.update(
                "INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, details) VALUES (?, ?, ?, ?, ?)",
                actorUserId, action, entityType, entityId, details);
    }

    public List<Map<String, Object>> findRecentAuditLogs() {
        return jdbcTemplate.queryForList(
                "SELECT a.*, u.full_name AS actor_name FROM audit_logs a LEFT JOIN users u ON a.actor_user_id = u.id ORDER BY a.created_at DESC LIMIT 50");
    }

    public Map<String, Object> getAdminMetrics() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("totalUsers", count("SELECT COUNT(*) FROM users"));
        m.put("totalSkills", count("SELECT COUNT(*) FROM skills WHERE is_active=TRUE"));
        m.put("activeEnrollments", count("SELECT COUNT(*) FROM enrollments WHERE status IN ('ACTIVE','RECOVERED')"));
        m.put("recoveryEvents", count("SELECT COUNT(*) FROM recovery_events"));
        m.put("completedEnrollments", count("SELECT COUNT(*) FROM enrollments WHERE status='COMPLETED'"));
        m.put("openComplaints", count("SELECT COUNT(*) FROM complaints WHERE status='OPEN'"));
        return m;
    }

    public List<Map<String, Object>> findSafeUserDirectory() {
        return jdbcTemplate.queryForList(
                "SELECT id, full_name, email, role, department, academic_year, preferred_language, " +
                        "credits_balance, reliability_score, average_rating, is_active, is_mentor_available, created_at " +
                        "FROM users ORDER BY created_at DESC");
    }

    public List<Map<String, Object>> findRecoveryHistory() {
        return jdbcTemplate.queryForList(
                "SELECT r.id, r.enrollment_id, s.name AS skill_name, om.full_name AS old_mentor_name, " +
                        "nm.full_name AS new_mentor_name, r.completed_topics_count, r.remaining_topics_count, " +
                        "r.recommended_score, r.status, r.reason, r.created_at " +
                        "FROM recovery_events r " +
                        "JOIN enrollments e ON r.enrollment_id = e.id " +
                        "JOIN skills s ON e.skill_id = s.id " +
                        "JOIN users om ON r.old_mentor_id = om.id " +
                        "LEFT JOIN users nm ON r.new_mentor_id = nm.id " +
                        "ORDER BY r.created_at DESC LIMIT 50");
    }

    public List<Map<String, Object>> findAnnouncements() {
        return jdbcTemplate.queryForList(
                "SELECT id, title, body, created_at FROM announcements WHERE is_active=TRUE ORDER BY created_at DESC LIMIT 20");
    }

    public void createAnnouncement(String title, String body, Long adminId) {
        jdbcTemplate.update(
                "INSERT INTO announcements (title, body, created_by, is_active) VALUES (?, ?, ?, TRUE)",
                title, body, adminId);
    }

    public List<Map<String, Object>> findAssessmentQuestions(Long skillId) {
        return jdbcTemplate.queryForList(
                "SELECT id, skill_id, question_text, option_a, option_b, option_c, option_d FROM assessment_questions WHERE skill_id=? ORDER BY id",
                skillId);
    }

    public List<Map<String, Object>> findAssessmentAnswerKey(Long skillId) {
        return jdbcTemplate.queryForList(
                "SELECT id, correct_option FROM assessment_questions WHERE skill_id=? ORDER BY id",
                skillId);
    }

    public void saveAssessmentAttempt(Long skillId, Long userId, int total, int correct, double scorePercent, boolean passed) {
        jdbcTemplate.update(
                "INSERT INTO assessment_attempts (skill_id, user_id, total_questions, correct_answers, score_percent, passed) VALUES (?, ?, ?, ?, ?, ?)",
                skillId, userId, total, correct, scorePercent, passed);
    }

    public List<Map<String, Object>> findAssessmentAttemptsByUser(Long userId) {
        return jdbcTemplate.queryForList(
                "SELECT a.id, s.name AS skill_name, a.total_questions, a.correct_answers, a.score_percent, a.passed, a.submitted_at " +
                        "FROM assessment_attempts a JOIN skills s ON a.skill_id = s.id WHERE a.user_id=? ORDER BY a.submitted_at DESC LIMIT 20",
                userId);
    }

    public List<Map<String, Object>> findEnrollmentsForCsvExport() {
        return jdbcTemplate.queryForList(
                "SELECT e.id, l.full_name AS learner_name, m.full_name AS mentor_name, s.name AS skill_name, " +
                        "e.status, e.progress_percent, e.recovery_count, e.started_at " +
                        "FROM enrollments e " +
                        "JOIN users l ON e.learner_id = l.id " +
                        "JOIN users m ON e.current_mentor_id = m.id " +
                        "JOIN skills s ON e.skill_id = s.id " +
                        "ORDER BY e.started_at DESC");
    }

    private int count(String sql) {
        Integer v = jdbcTemplate.queryForObject(sql, Integer.class);
        return v == null ? 0 : v;
    }
}

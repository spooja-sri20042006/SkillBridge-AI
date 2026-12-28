package com.skillbridge.dao;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public class LearningWorkspaceDao {

    private final JdbcTemplate jdbcTemplate;

    public LearningWorkspaceDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Map<String, Object>> findLessonByTopic(Long topicId) {
        return safeList("SELECT * FROM topic_lessons WHERE topic_id=? LIMIT 1", topicId);
    }

    public List<Map<String, Object>> findResourcesByTopic(Long topicId) {
        return safeList("SELECT id, resource_type, title, url, provider, description FROM lesson_resources WHERE topic_id=? ORDER BY id", topicId);
    }

    public List<Map<String, Object>> findPracticeByTopic(Long topicId) {
        return safeList("SELECT id, practice_type, prompt, starter_hint, expected_output, explanation FROM topic_practice_questions WHERE topic_id=? ORDER BY id", topicId);
    }

    public List<Map<String, Object>> findActivities(Long enrollmentId, Long topicId) {
        return safeList(
                "SELECT activity_type, verification_status, response_text, recorded_at " +
                        "FROM learning_activity_progress WHERE enrollment_id=? AND topic_id=? ORDER BY recorded_at DESC",
                enrollmentId, topicId);
    }

    public void recordActivitySafe(Long enrollmentId, Long topicId, Long userId, String activityType,
                                   String verificationStatus, String responseText) {
        try {
            jdbcTemplate.update(
                    "INSERT INTO learning_activity_progress (enrollment_id, topic_id, user_id, activity_type, verification_status, response_text) " +
                            "VALUES (?, ?, ?, ?, ?, ?) " +
                            "ON DUPLICATE KEY UPDATE verification_status=VALUES(verification_status), response_text=COALESCE(VALUES(response_text), response_text), recorded_at=NOW()",
                    enrollmentId, topicId, userId, activityType, verificationStatus, responseText);
        } catch (Exception ignored) {
            // Gracefully tolerate pre-v4 schema until 04_learning_workspace.sql is executed
        }
    }

    public boolean hasActivitySafe(Long enrollmentId, Long topicId, String activityType) {
        try {
            Integer c = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM learning_activity_progress WHERE enrollment_id=? AND topic_id=? AND activity_type=?",
                    Integer.class, enrollmentId, topicId, activityType);
            return c != null && c > 0;
        } catch (Exception ex) {
            // If v4 table is not yet migrated, don't break existing completion flow
            return true;
        }
    }

    public List<Map<String, Object>> findDoubts(Long enrollmentId, Long topicId) {
        return safeList(
                "SELECT d.id, d.question, d.mentor_reply, d.status, d.created_at, u.full_name AS learner_name " +
                        "FROM doubt_threads d JOIN users u ON d.learner_id = u.id " +
                        "WHERE d.enrollment_id=? AND d.topic_id=? ORDER BY d.created_at DESC",
                enrollmentId, topicId);
    }

    public void createDoubt(Long enrollmentId, Long topicId, Long learnerId, Long mentorId, String question) {
        jdbcTemplate.update(
                "INSERT INTO doubt_threads (enrollment_id, topic_id, learner_id, mentor_id, question, status) VALUES (?, ?, ?, ?, ?, 'OPEN')",
                enrollmentId, topicId, learnerId, mentorId, question);
    }

    public void replyDoubt(Long doubtId, Long mentorId, String reply) {
        jdbcTemplate.update(
                "UPDATE doubt_threads SET mentor_reply=?, status='ANSWERED' WHERE id=? AND mentor_id=?",
                reply, doubtId, mentorId);
    }

    public void resolveDoubt(Long doubtId, Long userId) {
        jdbcTemplate.update(
                "UPDATE doubt_threads SET status='RESOLVED' WHERE id=? AND (learner_id=? OR mentor_id=?)",
                doubtId, userId, userId);
    }

    public List<Map<String, Object>> findTeachBack(Long enrollmentId, Long topicId) {
        return safeList(
                "SELECT id, explanation_text, example_text, mentor_feedback, status, created_at " +
                        "FROM teach_back_submissions WHERE enrollment_id=? AND topic_id=? ORDER BY created_at DESC",
                enrollmentId, topicId);
    }

    public void saveTeachBack(Long enrollmentId, Long topicId, Long learnerId, String explanation, String example) {
        jdbcTemplate.update(
                "INSERT INTO teach_back_submissions (enrollment_id, topic_id, learner_id, explanation_text, example_text, status) " +
                        "VALUES (?, ?, ?, ?, ?, 'SUBMITTED') " +
                        "ON DUPLICATE KEY UPDATE explanation_text=VALUES(explanation_text), example_text=VALUES(example_text), status='SUBMITTED'",
                enrollmentId, topicId, learnerId, explanation, example);
    }

    public List<Map<String, Object>> findGroups() {
        return safeList(
                "SELECT g.id, g.name, g.description, s.name AS skill_name, " +
                        "(SELECT COUNT(*) FROM learning_group_members gm WHERE gm.group_id = g.id) AS member_count " +
                        "FROM learning_groups g JOIN skills s ON g.skill_id = s.id ORDER BY g.name");
    }

    public List<Map<String, Object>> findUserAchievements(Long userId) {
        return safeList(
                "SELECT a.code, a.title, a.description, ua.awarded_at " +
                        "FROM user_achievements ua JOIN achievements a ON ua.achievement_id = a.id " +
                        "WHERE ua.user_id=? ORDER BY ua.awarded_at DESC",
                userId);
    }

    public void awardAchievementSafe(Long userId, String code) {
        try {
            jdbcTemplate.update(
                    "INSERT IGNORE INTO user_achievements (user_id, achievement_id) " +
                            "SELECT ?, id FROM achievements WHERE code=?",
                    userId, code);
        } catch (Exception ignored) {
        }
    }

    private List<Map<String, Object>> safeList(String sql, Object... args) {
        try {
            return jdbcTemplate.queryForList(sql, args);
        } catch (Exception ex) {
            return List.of();
        }
    }
}

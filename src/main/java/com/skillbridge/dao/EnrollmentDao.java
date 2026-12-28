package com.skillbridge.dao;

import com.skillbridge.model.Enrollment;
import com.skillbridge.model.TopicProgress;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class EnrollmentDao {

    private final JdbcTemplate jdbcTemplate;

    public EnrollmentDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Long createExchangeRequest(Long learnerId, Long mentorId, Long skillId, double score,
                                      String explanation, String message, String preferredSlot) {
        String sql = "INSERT INTO exchange_requests (learner_id, mentor_id, skill_id, match_score, match_explanation, message, preferred_slot, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        KeyHolder kh = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, learnerId);
            ps.setLong(2, mentorId);
            ps.setLong(3, skillId);
            ps.setBigDecimal(4, BigDecimal.valueOf(score));
            ps.setString(5, explanation);
            ps.setString(6, message);
            ps.setString(7, preferredSlot);
            return ps;
        }, kh);
        return kh.getKey() == null ? null : kh.getKey().longValue();
    }

    public List<Map<String, Object>> findRequestsForMentor(Long mentorId) {
        return jdbcTemplate.queryForList(
                "SELECT r.id, r.learner_id, u.full_name AS learner_name, r.skill_id, s.name AS skill_name, " +
                        "r.match_score, r.match_explanation, r.message, r.preferred_slot, r.status, r.created_at " +
                        "FROM exchange_requests r " +
                        "JOIN users u ON r.learner_id = u.id " +
                        "JOIN skills s ON r.skill_id = s.id " +
                        "WHERE r.mentor_id = ? ORDER BY r.created_at DESC",
                mentorId);
    }

    public List<Map<String, Object>> findRequestsForLearner(Long learnerId) {
        return jdbcTemplate.queryForList(
                "SELECT r.id, r.mentor_id, u.full_name AS mentor_name, r.skill_id, s.name AS skill_name, " +
                        "r.match_score, r.match_explanation, r.message, r.preferred_slot, r.status, r.created_at " +
                        "FROM exchange_requests r " +
                        "JOIN users u ON r.mentor_id = u.id " +
                        "JOIN skills s ON r.skill_id = s.id " +
                        "WHERE r.learner_id = ? ORDER BY r.created_at DESC",
                learnerId);
    }

    public Optional<Map<String, Object>> findRequestById(Long requestId) {
        List<Map<String, Object>> list = jdbcTemplate.queryForList(
                "SELECT * FROM exchange_requests WHERE id = ?", requestId);
        return list.stream().findFirst();
    }

    public Optional<Long> findPendingRequestId(Long learnerId, Long mentorId, Long skillId) {
        List<Long> ids = jdbcTemplate.queryForList(
                "SELECT id FROM exchange_requests WHERE learner_id=? AND mentor_id=? AND skill_id=? AND status='PENDING' LIMIT 1",
                Long.class, learnerId, mentorId, skillId);
        return ids.stream().findFirst();
    }

    public Optional<Long> findActiveEnrollmentId(Long learnerId, Long skillId) {
        List<Long> ids = jdbcTemplate.queryForList(
                "SELECT id FROM enrollments WHERE learner_id=? AND skill_id=? AND status IN ('ACTIVE','RECOVERED','NEEDS_RECOVERY') LIMIT 1",
                Long.class, learnerId, skillId);
        return ids.stream().findFirst();
    }

    public String getTopicStatus(Long enrollmentId, Long topicId) {
        List<String> list = jdbcTemplate.queryForList(
                "SELECT status FROM enrollment_topic_progress WHERE enrollment_id=? AND topic_id=?",
                String.class, enrollmentId, topicId);
        return list.isEmpty() ? null : list.get(0);
    }

    public void updateRequestStatus(Long requestId, String status) {
        jdbcTemplate.update(
                "UPDATE exchange_requests SET status = ?, responded_at = NOW() WHERE id = ?",
                status, requestId);
    }

    public Long createEnrollment(Long learnerId, Long mentorId, Long skillId, Long requestId) {
        String sql = "INSERT INTO enrollments (learner_id, current_mentor_id, original_mentor_id, skill_id, request_id, status, recovery_count, progress_percent) " +
                "VALUES (?, ?, ?, ?, ?, 'ACTIVE', 0, 0.00)";
        KeyHolder kh = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, learnerId);
            ps.setLong(2, mentorId);
            ps.setLong(3, mentorId);
            ps.setLong(4, skillId);
            if (requestId == null) {
                ps.setNull(5, java.sql.Types.BIGINT);
            } else {
                ps.setLong(5, requestId);
            }
            return ps;
        }, kh);
        Long enrollmentId = kh.getKey() == null ? null : kh.getKey().longValue();
        if (enrollmentId != null) {
            jdbcTemplate.update(
                    "INSERT INTO enrollment_topic_progress (enrollment_id, topic_id, status, mentor_id) " +
                            "SELECT ?, id, 'PENDING', ? FROM skill_topics WHERE skill_id = ? ORDER BY topic_order",
                    enrollmentId, mentorId, skillId);
        }
        return enrollmentId;
    }

    public Optional<Enrollment> findEnrollmentById(Long enrollmentId) {
        List<Enrollment> list = jdbcTemplate.query(
                "SELECT e.*, l.full_name AS learner_name, m.full_name AS mentor_name, s.name AS skill_name " +
                        "FROM enrollments e " +
                        "JOIN users l ON e.learner_id = l.id " +
                        "JOIN users m ON e.current_mentor_id = m.id " +
                        "JOIN skills s ON e.skill_id = s.id " +
                        "WHERE e.id = ?",
                this::mapEnrollment, enrollmentId);
        return list.stream().findFirst();
    }

    public List<Enrollment> findEnrollmentsForLearner(Long learnerId) {
        return jdbcTemplate.query(
                "SELECT e.*, l.full_name AS learner_name, m.full_name AS mentor_name, s.name AS skill_name " +
                        "FROM enrollments e " +
                        "JOIN users l ON e.learner_id = l.id " +
                        "JOIN users m ON e.current_mentor_id = m.id " +
                        "JOIN skills s ON e.skill_id = s.id " +
                        "WHERE e.learner_id = ? ORDER BY e.started_at DESC",
                this::mapEnrollment, learnerId);
    }

    public List<Enrollment> findActiveEnrollmentsForMentor(Long mentorId) {
        return jdbcTemplate.query(
                "SELECT e.*, l.full_name AS learner_name, m.full_name AS mentor_name, s.name AS skill_name " +
                        "FROM enrollments e " +
                        "JOIN users l ON e.learner_id = l.id " +
                        "JOIN users m ON e.current_mentor_id = m.id " +
                        "JOIN skills s ON e.skill_id = s.id " +
                        "WHERE e.current_mentor_id = ? AND e.status IN ('ACTIVE', 'RECOVERED') ORDER BY e.started_at DESC",
                this::mapEnrollment, mentorId);
    }

    public List<TopicProgress> findTopicProgress(Long enrollmentId) {
        return jdbcTemplate.query(
                "SELECT p.*, t.topic_order, t.title AS topic_title " +
                        "FROM enrollment_topic_progress p " +
                        "JOIN skill_topics t ON p.topic_id = t.id " +
                        "WHERE p.enrollment_id = ? ORDER BY t.topic_order",
                (rs, rowNum) -> {
                    TopicProgress tp = new TopicProgress();
                    tp.setId(rs.getLong("id"));
                    tp.setEnrollmentId(rs.getLong("enrollment_id"));
                    tp.setTopicId(rs.getLong("topic_id"));
                    tp.setTopicOrder(rs.getInt("topic_order"));
                    tp.setTopicTitle(rs.getString("topic_title"));
                    tp.setStatus(rs.getString("status"));
                    long mId = rs.getLong("mentor_id");
                    tp.setMentorId(rs.wasNull() ? null : mId);
                    tp.setNotes(rs.getString("notes"));
                    Timestamp completed = rs.getTimestamp("completed_at");
                    tp.setCompletedAt(completed == null ? null : completed.toInstant());
                    return tp;
                },
                enrollmentId);
    }

    public void updateTopicStatus(Long enrollmentId, Long topicId, String status, String notes, Long mentorId) {
        if ("COMPLETED".equals(status)) {
            jdbcTemplate.update(
                    "UPDATE enrollment_topic_progress SET status='COMPLETED', notes=?, mentor_id=?, completed_at=NOW() " +
                            "WHERE enrollment_id=? AND topic_id=?",
                    notes, mentorId, enrollmentId, topicId);
        } else {
            jdbcTemplate.update(
                    "UPDATE enrollment_topic_progress SET status=?, notes=?, mentor_id=?, completed_at=NULL " +
                            "WHERE enrollment_id=? AND topic_id=?",
                    status, notes, mentorId, enrollmentId, topicId);
        }
        recalculateProgress(enrollmentId);
    }

    public void recalculateProgress(Long enrollmentId) {
        Integer total = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM enrollment_topic_progress WHERE enrollment_id=?", Integer.class, enrollmentId);
        Integer completed = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM enrollment_topic_progress WHERE enrollment_id=? AND status='COMPLETED'", Integer.class, enrollmentId);
        if (total != null && total > 0 && completed != null) {
            double pct = Math.round((completed * 10000.0) / total) / 100.0;
            String nextStatus = (completed.equals(total)) ? "COMPLETED" : null;
            if (nextStatus != null) {
                jdbcTemplate.update(
                        "UPDATE enrollments SET progress_percent=?, status='COMPLETED', completed_at=NOW() WHERE id=?",
                        BigDecimal.valueOf(pct), enrollmentId);
            } else {
                jdbcTemplate.update(
                        "UPDATE enrollments SET progress_percent=? WHERE id=?",
                        BigDecimal.valueOf(pct), enrollmentId);
            }
        }
    }

    public void markEnrollmentNeedsRecovery(Long enrollmentId) {
        jdbcTemplate.update("UPDATE enrollments SET status='NEEDS_RECOVERY' WHERE id=?", enrollmentId);
    }

    public void reassignMentor(Long enrollmentId, Long newMentorId) {
        jdbcTemplate.update(
                "UPDATE enrollments SET current_mentor_id=?, status='RECOVERED', recovery_count=recovery_count+1 WHERE id=?",
                newMentorId, enrollmentId);
        // Only update unfinished topics so completed topics preserve the original mentor history
        jdbcTemplate.update(
                "UPDATE enrollment_topic_progress SET mentor_id=? WHERE enrollment_id=? AND status <> 'COMPLETED'",
                newMentorId, enrollmentId);
    }

    public void recordRecoveryEvent(Long enrollmentId, Long oldMentorId, Long newMentorId, String reason,
                                    int completedCount, int remainingCount, String remainingTopicIds,
                                    Double recommendedScore, String status) {
        jdbcTemplate.update(
                "INSERT INTO recovery_events (enrollment_id, old_mentor_id, new_mentor_id, reason, completed_topics_count, " +
                        "remaining_topics_count, remaining_topic_ids, recommended_score, status, resolved_at) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, CASE WHEN ?='ASSIGNED' THEN NOW() ELSE NULL END)",
                enrollmentId, oldMentorId, newMentorId, reason, completedCount, remainingCount, remainingTopicIds,
                recommendedScore == null ? null : BigDecimal.valueOf(recommendedScore), status, status);
    }

    public void scheduleSession(Long enrollmentId, Long mentorId, Long learnerId, Long topicId, String scheduledAtIso, int durationMinutes, String meetingLink) {
        jdbcTemplate.update(
                "INSERT INTO learning_sessions (enrollment_id, mentor_id, learner_id, topic_id, scheduled_at, duration_minutes, meeting_link, status) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, 'SCHEDULED')",
                enrollmentId, mentorId, learnerId, topicId, scheduledAtIso, durationMinutes, meetingLink);
    }

    public List<Map<String, Object>> findSessionsForEnrollment(Long enrollmentId) {
        return jdbcTemplate.queryForList(
                "SELECT * FROM learning_sessions WHERE enrollment_id = ? ORDER BY scheduled_at DESC", enrollmentId);
    }

    private Enrollment mapEnrollment(java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        Enrollment e = new Enrollment();
        e.setId(rs.getLong("id"));
        e.setLearnerId(rs.getLong("learner_id"));
        e.setLearnerName(rs.getString("learner_name"));
        e.setCurrentMentorId(rs.getLong("current_mentor_id"));
        e.setCurrentMentorName(rs.getString("mentor_name"));
        e.setOriginalMentorId(rs.getLong("original_mentor_id"));
        e.setSkillId(rs.getLong("skill_id"));
        e.setSkillName(rs.getString("skill_name"));
        e.setStatus(rs.getString("status"));
        e.setRecoveryCount(rs.getInt("recovery_count"));
        e.setProgressPercent(rs.getBigDecimal("progress_percent"));
        Timestamp started = rs.getTimestamp("started_at");
        e.setStartedAt(started == null ? null : started.toInstant());
        Timestamp completed = rs.getTimestamp("completed_at");
        e.setCompletedAt(completed == null ? null : completed.toInstant());
        return e;
    }
}

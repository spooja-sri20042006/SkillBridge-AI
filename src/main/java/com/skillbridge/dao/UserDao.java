package com.skillbridge.dao;

import com.skillbridge.model.AvailabilitySlot;
import com.skillbridge.model.User;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class UserDao {

    private final JdbcTemplate jdbcTemplate;

    private static final RowMapper<User> USER_MAPPER = (rs, rowNum) -> {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setRole(rs.getString("role"));
        u.setDepartment(rs.getString("department"));
        int year = rs.getInt("academic_year");
        u.setAcademicYear(rs.wasNull() ? null : year);
        u.setPreferredLanguage(rs.getString("preferred_language"));
        u.setBio(rs.getString("bio"));
        u.setCreditsBalance(rs.getInt("credits_balance"));
        u.setReliabilityScore(rs.getBigDecimal("reliability_score"));
        u.setAverageRating(rs.getBigDecimal("average_rating"));
        u.setTotalRatings(rs.getInt("total_ratings"));
        u.setActive(rs.getBoolean("is_active"));
        u.setMentorAvailable(rs.getBoolean("is_mentor_available"));
        Timestamp created = rs.getTimestamp("created_at");
        u.setCreatedAt(created == null ? null : created.toInstant());
        return u;
    };

    public UserDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<User> findByEmail(String email) {
        List<User> list = jdbcTemplate.query(
                "SELECT * FROM users WHERE LOWER(email) = LOWER(?)", USER_MAPPER, email);
        return list.stream().findFirst();
    }

    public Optional<User> findById(Long id) {
        List<User> list = jdbcTemplate.query("SELECT * FROM users WHERE id = ?", USER_MAPPER, id);
        return list.stream().findFirst();
    }

    public List<User> findAllUsers() {
        return jdbcTemplate.query("SELECT * FROM users ORDER BY created_at DESC", USER_MAPPER);
    }

    public Long createUser(User user) {
        String sql = "INSERT INTO users (full_name, email, password_hash, role, department, academic_year, " +
                "preferred_language, bio, credits_balance, reliability_score, average_rating, total_ratings, " +
                "is_active, is_mentor_available) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 100.00, 0.00, 0, TRUE, TRUE)";
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail().toLowerCase());
            ps.setString(3, user.getPasswordHash());
            ps.setString(4, user.getRole() == null ? "STUDENT" : user.getRole());
            ps.setString(5, user.getDepartment());
            if (user.getAcademicYear() == null) {
                ps.setNull(6, java.sql.Types.TINYINT);
            } else {
                ps.setInt(6, user.getAcademicYear());
            }
            ps.setString(7, user.getPreferredLanguage() == null ? "English" : user.getPreferredLanguage());
            ps.setString(8, user.getBio());
            ps.setInt(9, user.getCreditsBalance());
            return ps;
        }, keyHolder);
        Number key = keyHolder.getKey();
        return key == null ? null : key.longValue();
    }

    public void updateProfile(Long userId, String fullName, String department, Integer year, String language, String bio, boolean mentorAvailable) {
        jdbcTemplate.update(
                "UPDATE users SET full_name=?, department=?, academic_year=?, preferred_language=?, bio=?, is_mentor_available=? WHERE id=?",
                fullName, department, year, language, bio, mentorAvailable, userId);
    }

    public void setMentorAvailability(Long userId, boolean available) {
        jdbcTemplate.update("UPDATE users SET is_mentor_available=? WHERE id=?", available, userId);
    }

    public void setUserActive(Long userId, boolean active) {
        jdbcTemplate.update("UPDATE users SET is_active=? WHERE id=?", active, userId);
    }

    /**
     * Atomic conditional update guaranteeing balance never goes negative.
     * Returns number of affected rows (0 means insufficient funds or user not found).
     */
    public int adjustCreditsAtomically(Long userId, int delta) {
        return jdbcTemplate.update(
                "UPDATE users SET credits_balance = credits_balance + ? WHERE id = ? AND (credits_balance + ?) >= 0",
                delta, userId, delta);
    }

    public int getCreditsBalance(Long userId) {
        Integer bal = jdbcTemplate.queryForObject("SELECT credits_balance FROM users WHERE id = ?", Integer.class, userId);
        return bal == null ? 0 : bal;
    }

    public void updateRatingStats(Long mentorId) {
        jdbcTemplate.update(
                "UPDATE users u SET " +
                        "average_rating = COALESCE((SELECT ROUND(AVG(r.rating), 2) FROM reviews r WHERE r.reviewee_id = u.id), 0.00), " +
                        "total_ratings = (SELECT COUNT(*) FROM reviews r WHERE r.reviewee_id = u.id) " +
                        "WHERE u.id = ?",
                mentorId);
    }

    public void adjustReliability(Long userId, double delta) {
        jdbcTemplate.update(
                "UPDATE users SET reliability_score = GREATEST(0.00, LEAST(100.00, reliability_score + ?)) WHERE id = ?",
                delta, userId);
    }

    public List<AvailabilitySlot> findAvailabilityByUser(Long userId) {
        return jdbcTemplate.query(
                "SELECT id, user_id, day_of_week, start_time, end_time FROM availability_slots WHERE user_id=? ORDER BY day_of_week, start_time",
                (rs, rowNum) -> {
                    AvailabilitySlot s = new AvailabilitySlot();
                    s.setId(rs.getLong("id"));
                    s.setUserId(rs.getLong("user_id"));
                    s.setDayOfWeek(rs.getInt("day_of_week"));
                    s.setStartTime(rs.getTime("start_time").toLocalTime());
                    s.setEndTime(rs.getTime("end_time").toLocalTime());
                    return s;
                },
                userId);
    }

    public void replaceAvailability(Long userId, List<AvailabilitySlot> slots) {
        jdbcTemplate.update("DELETE FROM availability_slots WHERE user_id=?", userId);
        for (AvailabilitySlot s : slots) {
            jdbcTemplate.update(
                    "INSERT INTO availability_slots (user_id, day_of_week, start_time, end_time) VALUES (?, ?, ?, ?)",
                    userId, s.getDayOfWeek(), java.sql.Time.valueOf(s.getStartTime()), java.sql.Time.valueOf(s.getEndTime()));
        }
    }
}

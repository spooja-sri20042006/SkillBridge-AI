package com.skillbridge.dao;

import com.skillbridge.model.Skill;
import com.skillbridge.model.SkillTopic;
import com.skillbridge.model.User;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class SkillDao {

    private final JdbcTemplate jdbcTemplate;

    public SkillDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Map<String, Object>> findAllCategories() {
        return jdbcTemplate.queryForList("SELECT id, name, description FROM skill_categories ORDER BY name");
    }

    public List<Skill> findAllActiveSkills(String query, Integer categoryId) {
        StringBuilder sql = new StringBuilder(
                "SELECT s.id, s.category_id, c.name AS category_name, s.name, s.description, s.difficulty_level, s.is_active " +
                        "FROM skills s JOIN skill_categories c ON s.category_id = c.id WHERE s.is_active = TRUE ");
        if (categoryId != null) {
            sql.append("AND s.category_id = ").append(categoryId).append(" ");
        }
        if (query != null && !query.isBlank()) {
            sql.append("AND (LOWER(s.name) LIKE ? OR LOWER(s.description) LIKE ?) ORDER BY s.name");
            String pattern = "%" + query.trim().toLowerCase() + "%";
            return jdbcTemplate.query(sql.toString(), this::mapSkill, pattern, pattern);
        }
        sql.append("ORDER BY s.name");
        return jdbcTemplate.query(sql.toString(), this::mapSkill);
    }

    public Optional<Skill> findSkillById(Long skillId) {
        List<Skill> list = jdbcTemplate.query(
                "SELECT s.id, s.category_id, c.name AS category_name, s.name, s.description, s.difficulty_level, s.is_active " +
                        "FROM skills s JOIN skill_categories c ON s.category_id = c.id WHERE s.id = ?",
                this::mapSkill, skillId);
        return list.stream().findFirst();
    }

    public List<SkillTopic> findTopicsBySkill(Long skillId) {
        return jdbcTemplate.query(
                "SELECT id, skill_id, topic_order, title, summary, estimated_minutes FROM skill_topics WHERE skill_id=? ORDER BY topic_order",
                (rs, rowNum) -> {
                    SkillTopic t = new SkillTopic();
                    t.setId(rs.getLong("id"));
                    t.setSkillId(rs.getLong("skill_id"));
                    t.setTopicOrder(rs.getInt("topic_order"));
                    t.setTitle(rs.getString("title"));
                    t.setSummary(rs.getString("summary"));
                    t.setEstimatedMinutes(rs.getInt("estimated_minutes"));
                    return t;
                },
                skillId);
    }

    public void upsertUserSkill(Long userId, Long skillId, String skillRole, String proficiency, int expMonths, boolean available) {
        jdbcTemplate.update(
                "INSERT INTO user_skills (user_id, skill_id, skill_role, proficiency, years_or_months_exp, is_available) " +
                        "VALUES (?, ?, ?, ?, ?, ?) " +
                        "ON DUPLICATE KEY UPDATE proficiency=VALUES(proficiency), years_or_months_exp=VALUES(years_or_months_exp), is_available=VALUES(is_available)",
                userId, skillId, skillRole, proficiency, expMonths, available);
    }

    public List<Map<String, Object>> findUserSkills(Long userId) {
        return jdbcTemplate.queryForList(
                "SELECT us.id, us.skill_id, s.name AS skill_name, c.name AS category_name, us.skill_role, " +
                        "us.proficiency, us.years_or_months_exp, us.is_available " +
                        "FROM user_skills us " +
                        "JOIN skills s ON us.skill_id = s.id " +
                        "JOIN skill_categories c ON s.category_id = c.id " +
                        "WHERE us.user_id = ? ORDER BY us.skill_role, s.name",
                userId);
    }

    public List<MentorCandidate> findEligibleMentorsForSkill(Long skillId, Long excludeUserId, Long excludeMentorId) {
        String sql = "SELECT u.id, u.full_name, u.department, u.preferred_language, u.reliability_score, u.average_rating, " +
                "us.proficiency, us.years_or_months_exp " +
                "FROM user_skills us " +
                "JOIN users u ON us.user_id = u.id " +
                "WHERE us.skill_id = ? AND us.skill_role = 'TEACH' AND us.is_available = TRUE " +
                "AND u.is_active = TRUE AND u.is_mentor_available = TRUE " +
                "AND u.id <> ? " +
                (excludeMentorId != null ? "AND u.id <> ? " : "") +
                "ORDER BY u.reliability_score DESC";

        if (excludeMentorId != null) {
            return jdbcTemplate.query(sql, (rs, rowNum) -> mapCandidate(rs), skillId, excludeUserId, excludeMentorId);
        }
        return jdbcTemplate.query(sql, (rs, rowNum) -> mapCandidate(rs), skillId, excludeUserId);
    }

    public void createSkill(Integer categoryId, String name, String description, String difficultyLevel) {
        jdbcTemplate.update(
                "INSERT INTO skills (category_id, name, description, difficulty_level, is_active) VALUES (?, ?, ?, ?, TRUE)",
                categoryId, name, description, difficultyLevel == null ? "BEGINNER" : difficultyLevel);
    }

    private Skill mapSkill(java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        Skill s = new Skill();
        s.setId(rs.getLong("id"));
        s.setCategoryId(rs.getInt("category_id"));
        s.setCategoryName(rs.getString("category_name"));
        s.setName(rs.getString("name"));
        s.setDescription(rs.getString("description"));
        s.setDifficultyLevel(rs.getString("difficulty_level"));
        s.setActive(rs.getBoolean("is_active"));
        return s;
    }

    private MentorCandidate mapCandidate(java.sql.ResultSet rs) throws java.sql.SQLException {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setFullName(rs.getString("full_name"));
        u.setDepartment(rs.getString("department"));
        u.setPreferredLanguage(rs.getString("preferred_language"));
        u.setReliabilityScore(rs.getBigDecimal("reliability_score"));
        u.setAverageRating(rs.getBigDecimal("average_rating"));
        return new MentorCandidate(u, rs.getString("proficiency"), rs.getInt("years_or_months_exp"));
    }

    public record MentorCandidate(User mentor, String proficiency, int experienceMonths) {}
}

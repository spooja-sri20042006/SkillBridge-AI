package com.skillbridge.controller.api;

import com.skillbridge.dao.SkillDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.AvailabilitySlot;
import com.skillbridge.model.Skill;
import com.skillbridge.model.SkillTopic;
import com.skillbridge.security.SessionAuthInterceptor;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class SkillApiController {

    private final SkillDao skillDao;
    private final UserDao userDao;

    public SkillApiController(SkillDao skillDao, UserDao userDao) {
        this.skillDao = skillDao;
        this.userDao = userDao;
    }

    @GetMapping("/categories")
    public List<Map<String, Object>> categories() {
        return skillDao.findAllCategories();
    }

    @GetMapping("/skills")
    public List<Skill> skills(@RequestParam(name = "q", required = false) String q,
                              @RequestParam(name = "categoryId", required = false) Integer categoryId) {
        return skillDao.findAllActiveSkills(q, categoryId);
    }

    @GetMapping("/skills/{id}/topics")
    public List<SkillTopic> skillTopics(@PathVariable("id") Long id) {
        return skillDao.findTopicsBySkill(id);
    }

    @GetMapping("/profile/skills")
    public List<Map<String, Object>> mySkills(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return skillDao.findUserSkills(userId);
    }

    @PostMapping("/profile/skills")
    public ResponseEntity<Map<String, Object>> saveMySkill(@RequestBody Map<String, Object> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long skillId = ((Number) body.get("skillId")).longValue();
        String skillRole = String.valueOf(body.getOrDefault("skillRole", "LEARN")).toUpperCase();
        String proficiency = String.valueOf(body.getOrDefault("proficiency", "BEGINNER")).toUpperCase();
        int expMonths = body.get("experienceMonths") instanceof Number n ? n.intValue() : 0;
        boolean available = !Boolean.FALSE.equals(body.get("available"));

        skillDao.upsertUserSkill(userId, skillId, skillRole, proficiency, expMonths, available);
        return ResponseEntity.ok(Map.of("message", "Skill profile updated."));
    }

    @GetMapping("/profile/availability")
    public List<AvailabilitySlot> myAvailability(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return userDao.findAvailabilityByUser(userId);
    }

    @PutMapping("/profile/availability")
    public ResponseEntity<Map<String, Object>> replaceAvailability(@RequestBody List<Map<String, Object>> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        List<AvailabilitySlot> slots = new ArrayList<>();
        for (Map<String, Object> item : body) {
            int day = ((Number) item.get("dayOfWeek")).intValue();
            LocalTime start = LocalTime.parse(String.valueOf(item.get("startTime")));
            LocalTime end = LocalTime.parse(String.valueOf(item.get("endTime")));
            if (!end.isAfter(start)) {
                throw new IllegalArgumentException("End time must be after start time.");
            }
            slots.add(new AvailabilitySlot(day, start, end));
        }
        userDao.replaceAvailability(userId, slots);
        return ResponseEntity.ok(Map.of("message", "Availability slots updated.", "count", slots.size()));
    }
}

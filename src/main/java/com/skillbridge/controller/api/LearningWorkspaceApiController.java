package com.skillbridge.controller.api;

import com.skillbridge.dao.EnrollmentDao;
import com.skillbridge.dao.LearningWorkspaceDao;
import com.skillbridge.model.Enrollment;
import com.skillbridge.security.SessionAuthInterceptor;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/workspace")
public class LearningWorkspaceApiController {

    private final LearningWorkspaceDao workspaceDao;
    private final EnrollmentDao enrollmentDao;

    public LearningWorkspaceApiController(LearningWorkspaceDao workspaceDao, EnrollmentDao enrollmentDao) {
        this.workspaceDao = workspaceDao;
        this.enrollmentDao = enrollmentDao;
    }

    @GetMapping("/topics/{enrollmentId}/{topicId}")
    public Map<String, Object> topicWorkspace(@PathVariable("enrollmentId") Long enrollmentId,
                                              @PathVariable("topicId") Long topicId,
                                              HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Enrollment e = enrollmentDao.findEnrollmentById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if (!userId.equals(e.getLearnerId()) && !userId.equals(e.getCurrentMentorId())
                && !"ADMIN".equals(session.getAttribute(SessionAuthInterceptor.SESSION_USER_ROLE))) {
            throw new SecurityException("Not authorized to access this learning workspace.");
        }

        // Automatically record LESSON_VIEWED activity when learner opens the lesson
        workspaceDao.recordActivitySafe(enrollmentId, topicId, userId, "LESSON_VIEWED", "ACCESSED", null);
        if (userId.equals(e.getLearnerId())) {
            workspaceDao.awardAchievementSafe(userId, "FIRST_LESSON");
        }

        List<Map<String, Object>> lessons = workspaceDao.findLessonByTopic(topicId);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("enrollmentId", enrollmentId);
        out.put("topicId", topicId);
        out.put("skillName", e.getSkillName());
        out.put("mentorName", e.getCurrentMentorName());
        out.put("isMentor", userId.equals(e.getCurrentMentorId()));
        out.put("lesson", lessons.isEmpty() ? null : lessons.get(0));
        out.put("resources", workspaceDao.findResourcesByTopic(topicId));
        out.put("practice", workspaceDao.findPracticeByTopic(topicId));
        out.put("activities", workspaceDao.findActivities(enrollmentId, topicId));
        out.put("doubts", workspaceDao.findDoubts(enrollmentId, topicId));
        out.put("teachBack", workspaceDao.findTeachBack(enrollmentId, topicId));
        out.put("sessions", enrollmentDao.findSessionsForEnrollment(enrollmentId));
        out.put("lessonViewed", workspaceDao.hasActivitySafe(enrollmentId, topicId, "LESSON_VIEWED"));
        return out;
    }

    @PostMapping("/activity")
    public ResponseEntity<Map<String, Object>> recordActivity(@RequestBody Map<String, Object> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long enrollmentId = ((Number) body.get("enrollmentId")).longValue();
        Long topicId = ((Number) body.get("topicId")).longValue();
        String type = String.valueOf(body.getOrDefault("activityType", "RESOURCE_OPENED")).toUpperCase();
        String status = "PRACTICE_SUBMITTED".equals(type) ? "SUBMITTED" : "ACCESSED";
        String responseText = body.get("responseText") == null ? null : String.valueOf(body.get("responseText"));
        workspaceDao.recordActivitySafe(enrollmentId, topicId, userId, type, status, responseText);
        return ResponseEntity.ok(Map.of("recorded", true, "activityType", type, "verificationStatus", status));
    }

    @PostMapping("/doubts")
    public ResponseEntity<Map<String, Object>> askDoubt(@RequestBody Map<String, Object> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long enrollmentId = ((Number) body.get("enrollmentId")).longValue();
        Long topicId = ((Number) body.get("topicId")).longValue();
        String question = String.valueOf(body.getOrDefault("question", "")).trim();
        if (question.isBlank()) {
            throw new IllegalArgumentException("Doubt question cannot be empty.");
        }
        Enrollment e = enrollmentDao.findEnrollmentById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        workspaceDao.createDoubt(enrollmentId, topicId, userId, e.getCurrentMentorId(), question);
        return ResponseEntity.ok(Map.of("message", "Doubt submitted to your mentor."));
    }

    @PostMapping("/doubts/{id}/reply")
    public ResponseEntity<Map<String, Object>> replyDoubt(@PathVariable("id") Long id,
                                                          @RequestBody Map<String, Object> body,
                                                          HttpSession session) {
        Long mentorId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        String reply = String.valueOf(body.getOrDefault("reply", "")).trim();
        if (reply.isBlank()) {
            throw new IllegalArgumentException("Reply text cannot be empty.");
        }
        workspaceDao.replyDoubt(id, mentorId, reply);
        return ResponseEntity.ok(Map.of("message", "Reply saved."));
    }

    @PutMapping("/doubts/{id}/resolve")
    public ResponseEntity<Map<String, Object>> resolveDoubt(@PathVariable("id") Long id, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        workspaceDao.resolveDoubt(id, userId);
        return ResponseEntity.ok(Map.of("status", "RESOLVED"));
    }

    @PostMapping("/teach-back")
    public ResponseEntity<Map<String, Object>> submitTeachBack(@RequestBody Map<String, Object> body, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long enrollmentId = ((Number) body.get("enrollmentId")).longValue();
        Long topicId = ((Number) body.get("topicId")).longValue();
        String explanation = String.valueOf(body.getOrDefault("explanation", "")).trim();
        String example = body.get("example") == null ? "" : String.valueOf(body.get("example")).trim();
        if (explanation.isBlank()) {
            throw new IllegalArgumentException("Please explain the topic in your own words.");
        }
        workspaceDao.saveTeachBack(enrollmentId, topicId, userId, explanation, example);
        workspaceDao.recordActivitySafe(enrollmentId, topicId, userId, "TEACH_BACK_SUBMITTED", "SUBMITTED", explanation);
        return ResponseEntity.ok(Map.of("message", "Teach Back submitted for mentor review."));
    }

    @GetMapping("/groups")
    public List<Map<String, Object>> groups() {
        return workspaceDao.findGroups();
    }

    @GetMapping("/achievements")
    public List<Map<String, Object>> achievements(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return workspaceDao.findUserAchievements(userId);
    }

    @PostMapping("/ai-assist")
    public Map<String, Object> aiAssist(@RequestBody Map<String, Object> body) {
        String topic = body.get("topic") == null ? "this topic" : String.valueOf(body.get("topic"));
        String mode = body.get("mode") == null ? "explain" : String.valueOf(body.get("mode"));
        boolean hasKey = (System.getenv("OPENAI_API_KEY") != null && !System.getenv("OPENAI_API_KEY").isBlank())
                || (System.getenv("GEMINI_API_KEY") != null && !System.getenv("GEMINI_API_KEY").isBlank());

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("providerConfigured", hasKey);
        out.put("mode", mode);
        if (!hasKey) {
            out.put("status", "UNAVAILABLE");
            out.put("label", "Study Guidance");
            out.put("message", "AI-powered guidance is currently unavailable. To study '" + topic +
                    "' effectively: (1) Read the Notes tab and copy the example code, " +
                    "(2) Submit your answer in the Practice tab, (3) Explain it in your own words in Teach Back, " +
                    "and (4) Ask your mentor in the Doubts tab if anything is unclear.");
        } else {
            out.put("status", "KEY_DETECTED");
            out.put("label", "AI provider environment key detected");
            out.put("message", "Connect the outbound HTTP client in LearningWorkspaceApiController for live generation.");
        }
        return out;
    }
}

package com.skillbridge.controller.api;

import com.skillbridge.dao.EnrollmentDao;
import com.skillbridge.dao.LearningWorkspaceDao;
import com.skillbridge.dao.PlatformDao;
import com.skillbridge.model.Enrollment;
import com.skillbridge.security.SessionAuthInterceptor;
import com.skillbridge.service.CreditService;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
public class EnrollmentApiController {

    private final EnrollmentDao enrollmentDao;
    private final PlatformDao platformDao;
    private final CreditService creditService;
    private final LearningWorkspaceDao workspaceDao;

    public EnrollmentApiController(EnrollmentDao enrollmentDao,
                                   PlatformDao platformDao,
                                   CreditService creditService,
                                   LearningWorkspaceDao workspaceDao) {
        this.enrollmentDao = enrollmentDao;
        this.platformDao = platformDao;
        this.creditService = creditService;
        this.workspaceDao = workspaceDao;
    }

    @PostMapping("/requests")
    public ResponseEntity<Map<String, Object>> sendRequest(@RequestBody Map<String, Object> body, HttpSession session) {
        Long learnerId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long mentorId = ((Number) body.get("mentorId")).longValue();
        Long skillId = ((Number) body.get("skillId")).longValue();
        if (learnerId.equals(mentorId)) {
            throw new IllegalArgumentException("You cannot send an exchange request to yourself.");
        }
        // Prevent duplicate pending request or duplicate active learning path
        Optional<Long> existingReq = enrollmentDao.findPendingRequestId(learnerId, mentorId, skillId);
        if (existingReq.isPresent()) {
            throw new IllegalStateException("A pending request already exists for this mentor and skill (#" + existingReq.get() + ").");
        }
        Optional<Long> existingEnr = enrollmentDao.findActiveEnrollmentId(learnerId, skillId);
        if (existingEnr.isPresent()) {
            throw new IllegalStateException("You already have an active learning path for this skill (Enrollment #" + existingEnr.get() + ").");
        }

        double score = body.get("matchScore") instanceof Number n ? n.doubleValue() : 0.0;
        String explanation = body.get("matchExplanation") == null ? null : String.valueOf(body.get("matchExplanation"));
        String message = body.get("message") == null ? null : String.valueOf(body.get("message"));
        String slot = body.get("preferredSlot") == null ? null : String.valueOf(body.get("preferredSlot"));

        Long requestId = enrollmentDao.createExchangeRequest(learnerId, mentorId, skillId, score, explanation, message, slot);
        platformDao.createNotification(mentorId, "New Skill Exchange Request",
                "A peer requested mentoring for skill #" + skillId + ".", "MATCH");
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("requestId", requestId, "status", "PENDING"));
    }

    @GetMapping("/requests")
    public Map<String, Object> myRequests(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("incoming", enrollmentDao.findRequestsForMentor(userId));
        out.put("outgoing", enrollmentDao.findRequestsForLearner(userId));
        return out;
    }

    @PostMapping("/requests/{id}/accept")
    @Transactional
    public ResponseEntity<Map<String, Object>> acceptRequest(@PathVariable("id") Long id, HttpSession session) {
        Long mentorId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Map<String, Object> req = enrollmentDao.findRequestById(id)
                .orElseThrow(() -> new IllegalArgumentException("Exchange request not found."));
        if (!mentorId.equals(((Number) req.get("mentor_id")).longValue())) {
            throw new SecurityException("Only the invited mentor can accept this request.");
        }
        if (!"PENDING".equals(req.get("status"))) {
            throw new IllegalStateException("Request is already " + req.get("status"));
        }

        Long learnerId = ((Number) req.get("learner_id")).longValue();
        Long skillId = ((Number) req.get("skill_id")).longValue();
        enrollmentDao.updateRequestStatus(id, "ACCEPTED");

        // Idempotent enrollment creation: prevent duplicate active paths
        Optional<Long> existingEnr = enrollmentDao.findActiveEnrollmentId(learnerId, skillId);
        Long enrollmentId = existingEnr.orElseGet(() -> enrollmentDao.createEnrollment(learnerId, mentorId, skillId, id));

        platformDao.createNotification(learnerId, "Request Accepted!",
                "Your mentor accepted your request. Enrollment #" + enrollmentId + " is ready in your Learning Workspace.", "SESSION");
        return ResponseEntity.ok(Map.of(
                "enrollmentId", enrollmentId,
                "status", "ACTIVE",
                "reusedExisting", existingEnr.isPresent()
        ));
    }

    @PostMapping("/requests/{id}/reject")
    public ResponseEntity<Map<String, Object>> rejectRequest(@PathVariable("id") Long id, HttpSession session) {
        Long mentorId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Map<String, Object> req = enrollmentDao.findRequestById(id)
                .orElseThrow(() -> new IllegalArgumentException("Exchange request not found."));
        if (!mentorId.equals(((Number) req.get("mentor_id")).longValue())) {
            throw new SecurityException("Only the invited mentor can reject this request.");
        }
        enrollmentDao.updateRequestStatus(id, "REJECTED");
        return ResponseEntity.ok(Map.of("status", "REJECTED"));
    }

    @GetMapping("/enrollments")
    public Map<String, Object> myEnrollments(HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        List<Enrollment> learning = enrollmentDao.findEnrollmentsForLearner(userId);
        List<Enrollment> mentoring = enrollmentDao.findActiveEnrollmentsForMentor(userId);
        return Map.of("learning", learning, "mentoring", mentoring);
    }

    @GetMapping("/enrollments/{id}")
    public Enrollment enrollmentDetail(@PathVariable("id") Long id, HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Enrollment e = enrollmentDao.findEnrollmentById(id)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if (!userId.equals(e.getLearnerId()) && !userId.equals(e.getCurrentMentorId())
                && !"ADMIN".equals(session.getAttribute(SessionAuthInterceptor.SESSION_USER_ROLE))) {
            throw new SecurityException("Not authorized to view this enrollment.");
        }
        e.setTopics(enrollmentDao.findTopicProgress(id));
        return e;
    }

    @PutMapping("/enrollments/{id}/topics/{topicId}")
    @Transactional
    public ResponseEntity<Map<String, Object>> updateTopic(@PathVariable("id") Long id,
                                                           @PathVariable("topicId") Long topicId,
                                                           @RequestBody Map<String, Object> body,
                                                           HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Enrollment e = enrollmentDao.findEnrollmentById(id)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if (!userId.equals(e.getLearnerId()) && !userId.equals(e.getCurrentMentorId())) {
            throw new SecurityException("Not authorized to update topic progress.");
        }
        String status = String.valueOf(body.getOrDefault("status", "PENDING")).toUpperCase();
        String notes = body.get("notes") == null ? null : String.valueOf(body.get("notes"));
        String previousStatus = enrollmentDao.getTopicStatus(id, topicId);

        // Backend-validated completion: require lesson accessed if v4 activity tracking is present
        if ("COMPLETED".equals(status) && !"COMPLETED".equals(previousStatus)) {
            boolean lessonViewed = workspaceDao.hasActivitySafe(id, topicId, "LESSON_VIEWED");
            boolean isMentorValidating = userId.equals(e.getCurrentMentorId());
            if (!lessonViewed && !isMentorValidating) {
                throw new IllegalArgumentException("Open and review the topic lesson before marking it completed.");
            }
        }

        enrollmentDao.updateTopicStatus(id, topicId, status, notes, e.getCurrentMentorId());

        // Prevent duplicate credit transfers when topic is already completed
        boolean creditsTransferred = false;
        if ("COMPLETED".equals(status) && !"COMPLETED".equals(previousStatus)) {
            creditService.transferSessionCredits(e.getLearnerId(), e.getCurrentMentorId(), id, 5);
            workspaceDao.awardAchievementSafe(e.getLearnerId(), "TOPIC_MASTER");
            creditsTransferred = true;
        }

        Enrollment updated = enrollmentDao.findEnrollmentById(id).orElse(e);
        return ResponseEntity.ok(Map.of(
                "status", status,
                "progressPercent", updated.getProgressPercent(),
                "creditsTransferred", creditsTransferred
        ));
    }

    @PostMapping("/enrollments/{id}/sessions")
    public ResponseEntity<Map<String, Object>> scheduleSession(@PathVariable("id") Long id,
                                                               @RequestBody Map<String, Object> body,
                                                               HttpSession session) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Enrollment e = enrollmentDao.findEnrollmentById(id)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if (!userId.equals(e.getLearnerId()) && !userId.equals(e.getCurrentMentorId())) {
            throw new SecurityException("Not authorized to schedule sessions.");
        }
        Long topicId = body.get("topicId") instanceof Number n ? n.longValue() : null;
        String scheduledAt = String.valueOf(body.get("scheduledAt"));
        int duration = body.get("durationMinutes") instanceof Number n ? n.intValue() : 45;
        String link = body.get("meetingLink") == null ? "" : String.valueOf(body.get("meetingLink")).trim();
        if (link.isBlank()) {
            // Unique per-session room identifier without exposing personal info
            String roomCode = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
            link = "https://meet.jit.si/SkillBridge-E" + id + "-" + roomCode;
        }
        enrollmentDao.scheduleSession(id, e.getCurrentMentorId(), e.getLearnerId(), topicId, scheduledAt, duration, link);
        platformDao.createNotification(
                userId.equals(e.getLearnerId()) ? e.getCurrentMentorId() : e.getLearnerId(),
                "Live Class Scheduled",
                "A live session for " + e.getSkillName() + " was scheduled (" + duration + " min).",
                "SESSION");
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                "message", "Session scheduled.",
                "meetingLink", link
        ));
    }
}

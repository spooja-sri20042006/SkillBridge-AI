package com.skillbridge.service;

import com.skillbridge.dao.EnrollmentDao;
import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.Enrollment;
import com.skillbridge.model.MatchResult;
import com.skillbridge.model.RecoveryPlan;
import com.skillbridge.model.TopicProgress;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * Automatic mentor recovery service.
 * When a mentor becomes unavailable, preserves completed topics, isolates remaining topics,
 * ranks eligible replacement mentors, and executes seamless handoff without restarting learning.
 */
@Service
public class RecoveryService {

    private final EnrollmentDao enrollmentDao;
    private final MatchingService matchingService;
    private final UserDao userDao;
    private final PlatformDao platformDao;

    public RecoveryService(EnrollmentDao enrollmentDao,
                           MatchingService matchingService,
                           UserDao userDao,
                           PlatformDao platformDao) {
        this.enrollmentDao = enrollmentDao;
        this.matchingService = matchingService;
        this.userDao = userDao;
        this.platformDao = platformDao;
    }

    public RecoveryPlan buildRecoveryPlan(Long enrollmentId, int maxAlternatives) {
        Enrollment enrollment = enrollmentDao.findEnrollmentById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        List<TopicProgress> allTopics = enrollmentDao.findTopicProgress(enrollmentId);

        List<TopicProgress> completed = allTopics.stream()
                .filter(t -> "COMPLETED".equals(t.getStatus()))
                .toList();
        List<TopicProgress> remaining = allTopics.stream()
                .filter(t -> !"COMPLETED".equals(t.getStatus()))
                .toList();

        RecoveryPlan plan = new RecoveryPlan();
        plan.setEnrollmentId(enrollment.getId());
        plan.setSkillId(enrollment.getSkillId());
        plan.setSkillName(enrollment.getSkillName());
        plan.setUnavailableMentorId(enrollment.getCurrentMentorId());
        plan.setCompletedTopics(completed);
        plan.setRemainingTopics(remaining);
        plan.setCompletedTopicsCount(completed.size());
        plan.setRemainingTopicsCount(remaining.size());

        if (remaining.isEmpty()) {
            plan.setRecommendedMentors(List.of());
            plan.setStatus("ALREADY_COMPLETED");
            return plan;
        }

        List<MatchResult> alternatives = matchingService.findBestMentors(
                enrollment.getLearnerId(),
                enrollment.getSkillId(),
                enrollment.getCurrentMentorId(),
                maxAlternatives);

        plan.setRecommendedMentors(alternatives);
        plan.setStatus(alternatives.isEmpty() ? "NO_MATCH_FOUND" : "READY");
        return plan;
    }

    @Transactional
    public RecoveryPlan markMentorUnavailableAndRecommend(Long enrollmentId, String reason, Long actorUserId) {
        Enrollment enrollment = enrollmentDao.findEnrollmentById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if ("COMPLETED".equals(enrollment.getStatus())) {
            throw new IllegalStateException("Enrollment is already completed; no recovery needed.");
        }

        Long oldMentorId = enrollment.getCurrentMentorId();
        enrollmentDao.markEnrollmentNeedsRecovery(enrollmentId);
        userDao.adjustReliability(oldMentorId, -2.5);

        RecoveryPlan plan = buildRecoveryPlan(enrollmentId, 5);
        String remainingIds = plan.getRemainingTopics().stream()
                .map(t -> String.valueOf(t.getTopicId()))
                .collect(Collectors.joining(","));

        Double topScore = plan.getRecommendedMentors().isEmpty() ? null : plan.getRecommendedMentors().get(0).getTotalScore();
        String eventStatus = plan.getRecommendedMentors().isEmpty() ? "NO_MATCH_FOUND" : "OPEN";

        enrollmentDao.recordRecoveryEvent(
                enrollmentId,
                oldMentorId,
                null,
                reason == null || reason.isBlank() ? "Mentor marked unavailable" : reason,
                plan.getCompletedTopicsCount(),
                plan.getRemainingTopicsCount(),
                remainingIds,
                topScore,
                eventStatus);

        platformDao.createNotification(
                enrollment.getLearnerId(),
                "Mentor Recovery Ready",
                "Your mentor is unavailable for " + enrollment.getSkillName() + ". " +
                        plan.getCompletedTopicsCount() + " completed topics are preserved and " +
                        plan.getRemainingTopicsCount() + " remaining topics are ready to resume.",
                "RECOVERY");

        platformDao.logAudit(actorUserId, "RECOVERY_TRIGGERED", "ENROLLMENT", enrollmentId,
                "Old mentor=" + oldMentorId + ", remainingTopics=" + plan.getRemainingTopicsCount());
        return plan;
    }

    @Transactional
    public void assignReplacementMentor(Long enrollmentId, Long newMentorId, String reason, Long actorUserId) {
        Enrollment enrollment = enrollmentDao.findEnrollmentById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found."));
        if (newMentorId.equals(enrollment.getLearnerId())) {
            throw new IllegalArgumentException("Learner cannot be assigned as their own mentor.");
        }
        if (newMentorId.equals(enrollment.getCurrentMentorId())) {
            throw new IllegalArgumentException("Replacement mentor must be different from current mentor.");
        }

        RecoveryPlan plan = buildRecoveryPlan(enrollmentId, 5);
        Long oldMentorId = enrollment.getCurrentMentorId();
        enrollmentDao.reassignMentor(enrollmentId, newMentorId);

        String remainingIds = plan.getRemainingTopics().stream()
                .map(t -> String.valueOf(t.getTopicId()))
                .collect(Collectors.joining(","));

        Double matchScore = plan.getRecommendedMentors().stream()
                .filter(m -> newMentorId.equals(m.getMentorId()))
                .map(MatchResult::getTotalScore)
                .findFirst()
                .orElse(null);

        enrollmentDao.recordRecoveryEvent(
                enrollmentId,
                oldMentorId,
                newMentorId,
                reason == null || reason.isBlank() ? "Learner accepted recommended replacement" : reason,
                plan.getCompletedTopicsCount(),
                plan.getRemainingTopicsCount(),
                remainingIds,
                matchScore,
                "ASSIGNED");

        platformDao.createNotification(
                newMentorId,
                "Recovery Handoff Assigned",
                "You are now mentoring " + enrollment.getLearnerName() + " for " + enrollment.getSkillName() +
                        ". " + plan.getCompletedTopicsCount() + " topics already completed; resume with " +
                        plan.getRemainingTopicsCount() + " remaining topics.",
                "RECOVERY");

        platformDao.logAudit(actorUserId, "RECOVERY_ASSIGNED", "ENROLLMENT", enrollmentId,
                "Reassigned from mentor " + oldMentorId + " to " + newMentorId);
    }
}

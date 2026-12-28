package com.skillbridge.model;

import java.util.List;

/**
 * Recovery recommendation payload preserving completed topics and listing only remaining topics.
 */
public class RecoveryPlan {
    private Long enrollmentId;
    private Long skillId;
    private String skillName;
    private Long unavailableMentorId;
    private int completedTopicsCount;
    private int remainingTopicsCount;
    private List<TopicProgress> completedTopics;
    private List<TopicProgress> remainingTopics;
    private List<MatchResult> recommendedMentors;
    private String status; // READY, NO_MATCH_FOUND, ALREADY_COMPLETED

    public Long getEnrollmentId() { return enrollmentId; }
    public void setEnrollmentId(Long enrollmentId) { this.enrollmentId = enrollmentId; }

    public Long getSkillId() { return skillId; }
    public void setSkillId(Long skillId) { this.skillId = skillId; }

    public String getSkillName() { return skillName; }
    public void setSkillName(String skillName) { this.skillName = skillName; }

    public Long getUnavailableMentorId() { return unavailableMentorId; }
    public void setUnavailableMentorId(Long unavailableMentorId) { this.unavailableMentorId = unavailableMentorId; }

    public int getCompletedTopicsCount() { return completedTopicsCount; }
    public void setCompletedTopicsCount(int completedTopicsCount) { this.completedTopicsCount = completedTopicsCount; }

    public int getRemainingTopicsCount() { return remainingTopicsCount; }
    public void setRemainingTopicsCount(int remainingTopicsCount) { this.remainingTopicsCount = remainingTopicsCount; }

    public List<TopicProgress> getCompletedTopics() { return completedTopics; }
    public void setCompletedTopics(List<TopicProgress> completedTopics) { this.completedTopics = completedTopics; }

    public List<TopicProgress> getRemainingTopics() { return remainingTopics; }
    public void setRemainingTopics(List<TopicProgress> remainingTopics) { this.remainingTopics = remainingTopics; }

    public List<MatchResult> getRecommendedMentors() { return recommendedMentors; }
    public void setRecommendedMentors(List<MatchResult> recommendedMentors) { this.recommendedMentors = recommendedMentors; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}

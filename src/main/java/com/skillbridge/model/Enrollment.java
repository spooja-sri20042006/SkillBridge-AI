package com.skillbridge.model;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public class Enrollment {
    private Long id;
    private Long learnerId;
    private String learnerName;
    private Long currentMentorId;
    private String currentMentorName;
    private Long originalMentorId;
    private Long skillId;
    private String skillName;
    private String status;
    private int recoveryCount;
    private BigDecimal progressPercent;
    private Instant startedAt;
    private Instant completedAt;
    private List<TopicProgress> topics;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getLearnerId() { return learnerId; }
    public void setLearnerId(Long learnerId) { this.learnerId = learnerId; }

    public String getLearnerName() { return learnerName; }
    public void setLearnerName(String learnerName) { this.learnerName = learnerName; }

    public Long getCurrentMentorId() { return currentMentorId; }
    public void setCurrentMentorId(Long currentMentorId) { this.currentMentorId = currentMentorId; }

    public String getCurrentMentorName() { return currentMentorName; }
    public void setCurrentMentorName(String currentMentorName) { this.currentMentorName = currentMentorName; }

    public Long getOriginalMentorId() { return originalMentorId; }
    public void setOriginalMentorId(Long originalMentorId) { this.originalMentorId = originalMentorId; }

    public Long getSkillId() { return skillId; }
    public void setSkillId(Long skillId) { this.skillId = skillId; }

    public String getSkillName() { return skillName; }
    public void setSkillName(String skillName) { this.skillName = skillName; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getRecoveryCount() { return recoveryCount; }
    public void setRecoveryCount(int recoveryCount) { this.recoveryCount = recoveryCount; }

    public BigDecimal getProgressPercent() { return progressPercent; }
    public void setProgressPercent(BigDecimal progressPercent) { this.progressPercent = progressPercent; }

    public Instant getStartedAt() { return startedAt; }
    public void setStartedAt(Instant startedAt) { this.startedAt = startedAt; }

    public Instant getCompletedAt() { return completedAt; }
    public void setCompletedAt(Instant completedAt) { this.completedAt = completedAt; }

    public List<TopicProgress> getTopics() { return topics; }
    public void setTopics(List<TopicProgress> topics) { this.topics = topics; }
}

package com.skillbridge.model;

import java.util.List;

/**
 * Result of the rule-based weighted mentor matching algorithm.
 * Weights: skill 40, proficiency 20, availability 15, reliability 10, rating 10, language 5.
 * Note: This is a deterministic rule-based scoring engine, not a trained ML model.
 */
public class MatchResult {
    private Long mentorId;
    private String mentorName;
    private String department;
    private String proficiency;
    private double totalScore;
    private double skillScore;
    private double proficiencyScore;
    private double availabilityScore;
    private double reliabilityScore;
    private double ratingScore;
    private double languageScore;
    private int overlappingSlots;
    private List<String> reasons;
    private String explanation;

    public Long getMentorId() { return mentorId; }
    public void setMentorId(Long mentorId) { this.mentorId = mentorId; }

    public String getMentorName() { return mentorName; }
    public void setMentorName(String mentorName) { this.mentorName = mentorName; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public String getProficiency() { return proficiency; }
    public void setProficiency(String proficiency) { this.proficiency = proficiency; }

    public double getTotalScore() { return totalScore; }
    public void setTotalScore(double totalScore) { this.totalScore = totalScore; }

    public double getSkillScore() { return skillScore; }
    public void setSkillScore(double skillScore) { this.skillScore = skillScore; }

    public double getProficiencyScore() { return proficiencyScore; }
    public void setProficiencyScore(double proficiencyScore) { this.proficiencyScore = proficiencyScore; }

    public double getAvailabilityScore() { return availabilityScore; }
    public void setAvailabilityScore(double availabilityScore) { this.availabilityScore = availabilityScore; }

    public double getReliabilityScore() { return reliabilityScore; }
    public void setReliabilityScore(double reliabilityScore) { this.reliabilityScore = reliabilityScore; }

    public double getRatingScore() { return ratingScore; }
    public void setRatingScore(double ratingScore) { this.ratingScore = ratingScore; }

    public double getLanguageScore() { return languageScore; }
    public void setLanguageScore(double languageScore) { this.languageScore = languageScore; }

    public int getOverlappingSlots() { return overlappingSlots; }
    public void setOverlappingSlots(int overlappingSlots) { this.overlappingSlots = overlappingSlots; }

    public List<String> getReasons() { return reasons; }
    public void setReasons(List<String> reasons) { this.reasons = reasons; }

    public String getExplanation() { return explanation; }
    public void setExplanation(String explanation) { this.explanation = explanation; }
}
